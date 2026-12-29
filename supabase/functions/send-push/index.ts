// Supabase Edge Function: send-push
// Purpose: Server-side FCM HTTP v1 Notification Dispatch across topics or user device tokens.
// Security:
//   - Firebase Admin SDK credentials MUST be supplied via Supabase Secrets
//     (FIREBASE_SERVICE_ACCOUNT JSON or FIREBASE_PROJECT_ID + FIREBASE_CLIENT_EMAIL + FIREBASE_PRIVATE_KEY).
//     No private keys are ever hardcoded in source.
//   - Caller MUST be either:
//       (a) Internal cron/service caller matching CRON_SECRET or SUPABASE_SERVICE_ROLE_KEY, OR
//       (b) Authenticated Supabase user with role 'admin' in public.user_roles.
//   - Never overwrites an existing personal notification's user_id back to 'global'.

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-cron-secret",
};

interface PushNotificationPayload {
  action?: string; // "process_scheduled"
  mode?: string;
  title?: string;
  body?: string;
  imageUrl?: string;
  userId?: string; // 'global' or specific auth.users UUID
  targetTopic?: string; // e.g. "all_users", "students", "teachers"
  targetTokens?: string[]; // Specific FCM device tokens
  targetSegment?: string;
  actionUrl?: string;
  actionLabel?: string;
  notificationId?: string;
  channel?: string;
  data?: Record<string, string>;
}

interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
}

function getServiceAccount(): ServiceAccount {
  const envJson = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (envJson) {
    const parsed = JSON.parse(envJson);
    if (!parsed.project_id || !parsed.client_email || !parsed.private_key) {
      throw new Error("FIREBASE_SERVICE_ACCOUNT secret is missing required fields.");
    }
    return {
      project_id: parsed.project_id,
      client_email: parsed.client_email,
      private_key: String(parsed.private_key).replace(/\\n/g, "\n"),
    };
  }

  const projectId = Deno.env.get("FIREBASE_PROJECT_ID");
  const clientEmail = Deno.env.get("FIREBASE_CLIENT_EMAIL");
  const privateKey = Deno.env.get("FIREBASE_PRIVATE_KEY");

  if (!projectId || !clientEmail || !privateKey) {
    throw new Error(
      "Missing Firebase Admin credentials. Set FIREBASE_SERVICE_ACCOUNT (or FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY) in Supabase Function Secrets."
    );
  }

  return {
    project_id: projectId,
    client_email: clientEmail,
    private_key: privateKey.replace(/\\n/g, "\n"),
  };
}

function base64UrlEncode(str: string): string {
  return btoa(unescape(encodeURIComponent(str)))
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

function arrayBufferToBase64Url(buffer: ArrayBuffer): string {
  const bytes = new Uint8Array(buffer);
  let binary = "";
  for (let i = 0; i < bytes.byteLength; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

function timingSafeEqual(a: string, b: string): boolean {
  if (!a || !b || a.length !== b.length) return false;
  let mismatch = 0;
  for (let i = 0; i < a.length; i++) {
    mismatch |= a.charCodeAt(i) ^ b.charCodeAt(i);
  }
  return mismatch === 0;
}

async function getGoogleOAuth2Token(sa: ServiceAccount): Promise<string> {
  const pem = sa.private_key
    .replace(/-----BEGIN PRIVATE KEY-----/g, "")
    .replace(/-----END PRIVATE KEY-----/g, "")
    .replace(/\s+/g, "");

  const rawBinary = atob(pem);
  const binaryDer = new Uint8Array(rawBinary.length);
  for (let i = 0; i < rawBinary.length; i++) {
    binaryDer[i] = rawBinary.charCodeAt(i);
  }

  const key = await crypto.subtle.importKey(
    "pkcs8",
    binaryDer.buffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const now = Math.floor(Date.now() / 1000);
  const header = { alg: "RS256", typ: "JWT" };
  const claim = {
    iss: sa.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    exp: now + 3600,
    iat: now,
  };

  const unsigned = `${base64UrlEncode(JSON.stringify(header))}.${base64UrlEncode(JSON.stringify(claim))}`;
  const sigBuffer = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(unsigned)
  );

  const jwt = `${unsigned}.${arrayBufferToBase64Url(sigBuffer)}`;

  const tokenRes = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  const json = await tokenRes.json();
  if (!json.access_token) {
    throw new Error(`Google OAuth2 Error: ${JSON.stringify(json)}`);
  }

  return json.access_token;
}

async function authorizeCaller(
  req: Request,
  supabaseUrl: string,
  supabaseAnonKey: string,
  supabaseServiceKey: string
): Promise<{ ok: boolean; reason?: string }> {
  const authHeader = req.headers.get("Authorization") ?? req.headers.get("authorization") ?? "";
  const bearerToken = authHeader.replace(/^Bearer\s+/i, "").trim();
  const cronSecretHeader = req.headers.get("x-cron-secret") ?? "";
  const envCronSecret = Deno.env.get("CRON_SECRET") ?? "";

  // 1. Internal service role key or shared cron secret
  if (supabaseServiceKey && timingSafeEqual(bearerToken, supabaseServiceKey)) {
    return { ok: true };
  }
  if (envCronSecret && timingSafeEqual(cronSecretHeader, envCronSecret)) {
    return { ok: true };
  }

  // 2. Authenticated Supabase user with 'admin' role in public.user_roles
  if (!bearerToken || !supabaseServiceKey) {
    return { ok: false, reason: "Missing admin session token" };
  }

  const userClient = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: `Bearer ${bearerToken}` } },
  });
  const { data: userData, error: userErr } = await userClient.auth.getUser();
  if (userErr || !userData?.user) {
    return { ok: false, reason: "Invalid session token" };
  }

  const adminClient = createClient(supabaseUrl, supabaseServiceKey);
  const { data: roleRow } = await adminClient
    .from("user_roles")
    .select("role")
    .eq("user_id", userData.user.id)
    .eq("role", "admin")
    .maybeSingle();

  if (!roleRow) {
    return { ok: false, reason: "Admin role required" };
  }

  return { ok: true };
}

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    if (!supabaseUrl || !supabaseServiceKey) {
      return new Response(
        JSON.stringify({ error: "Server Supabase configuration is incomplete." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const authCheck = await authorizeCaller(
      req,
      supabaseUrl,
      supabaseAnonKey,
      supabaseServiceKey
    );
    if (!authCheck.ok) {
      return new Response(
        JSON.stringify({ error: `Unauthorized: ${authCheck.reason}` }),
        { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const adminClient = createClient(supabaseUrl, supabaseServiceKey);
    const payload: PushNotificationPayload = await req.json();

    // -------------------------------------------------------------
    // AUTOMATED SCHEDULED NOTIFICATIONS DISPATCHER
    // -------------------------------------------------------------
    if (payload.action === "process_scheduled" || payload.mode === "process_scheduled") {
      const nowIso = new Date().toISOString();
      const { data: dueNotifications, error: fetchErr } = await adminClient
        .from("notifications")
        .select("*")
        .eq("status", "scheduled")
        .not("scheduled_at", "is", null)
        .lte("scheduled_at", nowIso);

      if (fetchErr) {
        return new Response(JSON.stringify({ error: fetchErr.message }), {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }

      const processed: Array<Record<string, unknown>> = [];
      const pushEnabled = await isAdminPushEnabled(adminClient);
      const sa = pushEnabled ? getServiceAccount() : null;
      const accessToken = sa ? await getGoogleOAuth2Token(sa) : "";
      const fcmEndpoint = sa ? `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send` : "";

      for (const item of dueNotifications || []) {
        await adminClient
          .from("notifications")
          .update({ status: "sent", created_at: nowIso })
          .eq("id", item.id);

        let fcmStatus = pushEnabled ? "skipped_or_not_push" : "push_disabled_by_admin";

        if (item.channel === "push" && pushEnabled && accessToken) {
          try {
            const notificationPayload = {
              title: item.title,
              body: item.message,
              ...(item.image_url ? { image: item.image_url } : {}),
            };
            const dataPayload = {
              notification_id: String(item.id),
              action_url: item.action_url || "/tests",
              image_url: item.image_url || "",
              type: item.type || "alert",
              channel: item.channel,
              action_label: item.action_label || "Open",
            };
            const targetConfig = await resolveTarget(
              adminClient,
              item.user_id,
              item.target_segment,
              undefined
            );
            const statuses = await sendFcmMessages(
              fcmEndpoint,
              accessToken,
              targetConfig,
              notificationPayload,
              dataPayload,
              item.image_url,
              item.action_url || "/tests"
            );
            const deliveredCount = statuses.filter((s) => s.ok).length;
            const failedCount = statuses.filter((s) => !s.ok).length;
            await recordDeliveryCounts(adminClient, String(item.id), deliveredCount, failedCount);
            fcmStatus = deliveredCount > 0 ? "dispatched" : "failed";
          } catch (e: unknown) {
            const msg = e instanceof Error ? e.message : String(e);
            fcmStatus = `fcm_err_${msg}`;
          }
        }

        processed.push({
          id: item.id,
          title: item.title,
          channel: item.channel,
          fcm: fcmStatus,
        });
      }

      return new Response(
        JSON.stringify({
          success: true,
          processedCount: processed.length,
          items: processed,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // -------------------------------------------------------------
    // DIRECT / BROADCAST PUSH DISPATCH
    // -------------------------------------------------------------
    const {
      title,
      body,
      imageUrl,
      userId,
      targetTopic,
      targetTokens,
      targetSegment,
      actionUrl,
      actionLabel,
      notificationId,
      channel = "push",
      data = {},
    } = payload;

    if (!title || !body) {
      return new Response(JSON.stringify({ error: "Title and body are required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const notifId = notificationId || `notif-${Date.now()}`;
    const segment = targetSegment || targetTopic || "all";
    const clickUrl = actionUrl || data.action_url || "/tests";
    const label = actionLabel || data.action_label || "Open";

    // Preserve existing user_id when notificationId already exists in DB (never overwrite personal -> global!)
    const { data: existing } = await adminClient
      .from("notifications")
      .select("id, user_id")
      .eq("id", notifId)
      .maybeSingle();

    const effectiveUserId = existing?.user_id ?? (userId && userId.trim().length > 0 ? userId.trim() : "global");

    if (!existing) {
      await adminClient.from("notifications").insert({
        id: notifId,
        user_id: effectiveUserId,
        title,
        message: body,
        type: data.type || "alert",
        channel,
        target_segment: segment,
        action_url: clickUrl,
        action_label: label,
        image_url: imageUrl || null,
        is_read: false,
        status: "sent",
      });
    }

    // Respect global Admin Notification Settings (app_configs.notification_settings.enable_push)
    const pushEnabled = await isAdminPushEnabled(adminClient);
    if (!pushEnabled) {
      return new Response(
        JSON.stringify({
          success: true,
          notificationId: notifId,
          fcmDispatched: false,
          skipped: true,
          reason: "push_disabled_by_admin",
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Obtain Google OAuth2 Token for FCM v1 API
    const sa = getServiceAccount();
    const accessToken = await getGoogleOAuth2Token(sa);
    const fcmEndpoint = `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`;

    const notificationPayload = {
      title,
      body,
      ...(imageUrl ? { image: imageUrl } : {}),
    };

    const dataPayload: Record<string, string> = {
      ...data,
      notification_id: notifId,
      action_url: clickUrl,
      action_label: label,
      image_url: imageUrl || "",
      type: data.type || "alert",
      channel,
    };

    const targetConfig = await resolveTarget(
      adminClient,
      effectiveUserId,
      targetTopic || segment,
      targetTokens
    );

    const results = await sendFcmMessages(
      fcmEndpoint,
      accessToken,
      targetConfig,
      notificationPayload,
      dataPayload,
      imageUrl,
      clickUrl
    );

    const deliveredCount = results.filter((r) => r.ok).length;
    const failedCount = results.filter((r) => !r.ok).length;
    await recordDeliveryCounts(adminClient, notifId, deliveredCount, failedCount);

    const hasSuccess = deliveredCount > 0;

    return new Response(
      JSON.stringify({
        success: true,
        notificationId: notifId,
        fcmDispatched: hasSuccess,
        deliveredCount,
        failedCount,
        results,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal server error";
    return new Response(
      JSON.stringify({ success: false, error: message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});

async function isAdminPushEnabled(
  adminClient: ReturnType<typeof createClient>
): Promise<boolean> {
  try {
    const { data } = await adminClient
      .from("app_configs")
      .select("value")
      .eq("key", "notification_settings")
      .maybeSingle();
    if (data && data.value && typeof data.value === "object") {
      const val = data.value as Record<string, unknown>;
      if (typeof val.enable_push === "boolean") {
        return val.enable_push;
      }
    }
  } catch (_) {}
  return true;
}

async function recordDeliveryCounts(
  adminClient: ReturnType<typeof createClient>,
  notifId: string,
  deliveredCount: number,
  failedCount: number
): Promise<void> {
  try {
    await adminClient
      .from("notifications")
      .update({
        delivered_count: deliveredCount,
        failed_count: failedCount,
      })
      .eq("id", notifId);
  } catch (_) {}
}

async function resolveTarget(
  adminClient: ReturnType<typeof createClient>,
  userId: string | undefined,
  segmentOrTopic: string | undefined,
  explicitTokens: string[] | undefined
): Promise<{ tokens?: string[]; topic?: string; extraWebTokens?: string[] }> {
  if (explicitTokens && explicitTokens.length > 0) {
    return { tokens: explicitTokens.filter((t) => Boolean(t && t.trim())) };
  }

  // Personal notification: look up that specific user's registered FCM tokens
  if (userId && userId !== "global") {
    const { data: rows } = await adminClient
      .from("user_device_tokens")
      .select("token")
      .eq("user_id", userId);
    const tokens = (rows || [])
      .map((r: { token?: string }) => r.token?.trim() || "")
      .filter((t: string) => t.length > 0);
    return { tokens };
  }

  const normalized = (segmentOrTopic || "all")
    .toLowerCase()
    .trim()
    .replace(/[^a-zA-Z0-9-_.~%]/g, "_");

  // Global broadcast: mobile devices via all_users topic + Web tokens directly
  // (Web SDK cannot subscribe to FCM topics client-side)
  if (normalized === "all" || normalized === "all_users") {
    let extraWebTokens: string[] = [];
    try {
      const { data: webRows } = await adminClient
        .from("user_device_tokens")
        .select("token")
        .eq("platform", "web");
      extraWebTokens = Array.from(
        new Set(
          (webRows || [])
            .map((r: { token?: string }) => r.token?.trim() || "")
            .filter((t: string) => t.length > 0)
        )
      );
    } catch (_) {}
    return { topic: "all_users", extraWebTokens };
  }

  // Segment targeting: resolve real registered tokens from DB so even existing
  // app builds without custom topic subscriptions receive segment pushes.
  try {
    let matchedUserIds: string[] = [];
    const now = Date.now();

    if (normalized === "premium" || normalized === "pro") {
      const { data } = await adminClient
        .from("profiles")
        .select("id, subscription_end_date")
        .eq("subscription_status", "premium");
      matchedUserIds = (data || [])
        .filter((p: { subscription_end_date?: string | null }) =>
          !p.subscription_end_date || new Date(p.subscription_end_date).getTime() > now
        )
        .map((p: { id: string }) => p.id);
    } else if (normalized === "new") {
      const cutoff = new Date(now - 7 * 86400_000).toISOString();
      const { data } = await adminClient
        .from("profiles")
        .select("id")
        .gte("created_at", cutoff);
      matchedUserIds = (data || []).map((p: { id: string }) => p.id);
    } else if (normalized === "active") {
      const cutoff = new Date(now - 7 * 86400_000).toISOString();
      const { data } = await adminClient
        .from("user_device_tokens")
        .select("token")
        .gte("last_seen_at", cutoff);
      const tokens = (data || [])
        .map((r: { token?: string }) => r.token?.trim() || "")
        .filter((t: string) => t.length > 0);
      return { tokens: Array.from(new Set(tokens)) };
    } else if (normalized === "inactive") {
      const cutoff = new Date(now - 3 * 86400_000).toISOString();
      const { data } = await adminClient
        .from("user_device_tokens")
        .select("token")
        .lt("last_seen_at", cutoff);
      const tokens = (data || [])
        .map((r: { token?: string }) => r.token?.trim() || "")
        .filter((t: string) => t.length > 0);
      return { tokens: Array.from(new Set(tokens)) };
    } else if (normalized === "quiz_participants") {
      const { data } = await adminClient
        .from("attempts")
        .select("user_id")
        .limit(5000);
      matchedUserIds = Array.from(
        new Set((data || []).map((a: { user_id?: string }) => a.user_id || "").filter(Boolean))
      );
    } else if (normalized === "vip" || normalized === "rankers") {
      const { data } = await adminClient
        .from("profiles")
        .select("id")
        .order("coins", { ascending: false })
        .limit(50);
      matchedUserIds = (data || []).map((p: { id: string }) => p.id);
    } else if (normalized === "students" || normalized === "teachers") {
      const roleVal = normalized === "teachers" ? "teacher" : "student";
      const { data } = await adminClient
        .from("profiles")
        .select("id")
        .ilike("role", `%${roleVal}%`);
      matchedUserIds = (data || []).map((p: { id: string }) => p.id);
    } else {
      // Unknown custom segment: fall back to FCM topic
      return { topic: normalized };
    }

    if (matchedUserIds.length === 0) {
      return { tokens: [] };
    }

    const tokens: string[] = [];
    for (let i = 0; i < matchedUserIds.length; i += 200) {
      const batch = matchedUserIds.slice(i, i + 200);
      const { data: tokenRows } = await adminClient
        .from("user_device_tokens")
        .select("token")
        .in("user_id", batch);
      for (const r of tokenRows || []) {
        const tok = (r as { token?: string }).token?.trim();
        if (tok) tokens.push(tok);
      }
    }
    return { tokens: Array.from(new Set(tokens)) };
  } catch (_) {
    return { topic: normalized };
  }
}

async function sendFcmMessages(
  fcmEndpoint: string,
  accessToken: string,
  target: { tokens?: string[]; topic?: string; extraWebTokens?: string[] },
  notificationPayload: Record<string, unknown>,
  dataPayload: Record<string, string>,
  imageUrl: string | undefined,
  clickUrl: string
): Promise<Array<{ ok: boolean; status?: number; target: string; error?: string }>> {
  const androidConfig = {
    priority: "high",
    notification: {
      channel_id: "rankearn_broadcasts",
      sound: "default",
      default_vibrate_timings: true,
      ...(imageUrl ? { notification_priority: "PRIORITY_HIGH" } : {}),
    },
  };

  const webpushConfig = {
    headers: { Urgency: "high" },
    notification: {
      title: notificationPayload.title,
      body: notificationPayload.body,
      icon: "/icons/Icon-192.png",
      ...(imageUrl ? { image: imageUrl } : {}),
    },
    fcm_options: { link: clickUrl },
  };

  if (target.tokens) {
    if (target.tokens.length === 0) {
      return [{ ok: false, target: "tokens:empty", error: "No registered device tokens" }];
    }
    const results: Array<{ ok: boolean; status?: number; target: string; error?: string }> = [];
    for (const token of target.tokens) {
      try {
        const res = await fetch(fcmEndpoint, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${accessToken}`,
          },
          body: JSON.stringify({
            message: {
              token,
              notification: notificationPayload,
              data: dataPayload,
              android: androidConfig,
              webpush: webpushConfig,
            },
          }),
        });
        results.push({ ok: res.ok, status: res.status, target: token });
      } catch (e: unknown) {
        const msg = e instanceof Error ? e.message : String(e);
        results.push({ ok: false, target: token, error: msg });
      }
    }
    return results;
  }

  const topic = target.topic || "all_users";
  const allResults: Array<{ ok: boolean; status?: number; target: string; error?: string }> = [];
  const res = await fetch(fcmEndpoint, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${accessToken}`,
    },
    body: JSON.stringify({
      message: {
        topic,
        notification: notificationPayload,
        data: dataPayload,
        android: androidConfig,
        webpush: webpushConfig,
      },
    }),
  });
  allResults.push({ ok: res.ok, status: res.status, target: `topic:${topic}` });

  // Also fan out global broadcasts directly to registered Web Push tokens
  if (target.extraWebTokens && target.extraWebTokens.length > 0) {
    for (const token of target.extraWebTokens) {
      try {
        const webRes = await fetch(fcmEndpoint, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${accessToken}`,
          },
          body: JSON.stringify({
            message: {
              token,
              notification: notificationPayload,
              data: dataPayload,
              webpush: webpushConfig,
            },
          }),
        });
        allResults.push({ ok: webRes.ok, status: webRes.status, target: token });
      } catch (e: unknown) {
        const msg = e instanceof Error ? e.message : String(e);
        allResults.push({ ok: false, target: token, error: msg });
      }
    }
  }
  return allResults;
}
