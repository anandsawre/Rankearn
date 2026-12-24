// Supabase Edge Function: submit-quiz
// Purpose: Privileged server-side scoring and attempt finalization.
// Prevents client tampering of test scores, coin rewards, or accuracy.

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface SubmitQuizPayload {
  testId: string;
  answers: Record<string, number | null>; // questionId -> selectedOptionIndex (0-3)
  timeTakenSeconds: number;
  startTime?: string;
  endTime?: string;
  isTournament?: boolean;
}

serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return new Response(JSON.stringify({ error: "Missing Authorization header" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const token = authHeader.replace(/^Bearer\s+/i, "").trim();
    if (!token) {
      return new Response(JSON.stringify({ error: "Empty Bearer token" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Initialize Supabase Client with caller's JWT
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    const userClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: `Bearer ${token}` } },
    });

    // Verify user identity explicitly using the extracted JWT
    const { data: { user }, error: userError } = await userClient.auth.getUser(token);
    if (userError || !user) {
      return new Response(
        JSON.stringify({
          error: "Unauthorized user session",
          details: userError?.message ?? "Invalid token",
        }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    const body: SubmitQuizPayload = await req.json();
    const { testId, answers, timeTakenSeconds } = body;

    if (!testId || !answers) {
      return new Response(JSON.stringify({ error: "Invalid test submission payload" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Use Service Role client to retrieve true answer keys (RLS may hide correct answers during active test)
    const adminClient = createClient(supabaseUrl, supabaseServiceKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    // 1. Fetch Test configuration
    const { data: test, error: testError } = await adminClient
      .from("tests")
      .select("id, title, negative_marking, is_tournament")
      .eq("id", testId)
      .maybeSingle();

    if (testError) {
      return new Response(
        JSON.stringify({
          error: "Failed to query test record",
          testId,
          details: testError.message,
          code: testError.code,
        }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    if (!test) {
      return new Response(
        JSON.stringify({ error: "Test not found", testId }),
        {
          status: 404,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // 2. Fetch all true questions for this test
    const { data: questions, error: qError } = await adminClient
      .from("questions")
      .select("id, correct_answer")
      .eq("test_id", testId);

    if (qError || !questions) {
      return new Response(JSON.stringify({ error: "Failed to load test questions" }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 3. Compute Official Server-Verified Score
    let correctCount = 0;
    let wrongCount = 0;
    let skippedCount = 0;
    let rawScore = 0.0;
    const negMark = Number(test.negative_marking || 0.0);

    for (const q of questions) {
      const selected = answers[q.id];
      if (selected === undefined || selected === null || selected === -1) {
        skippedCount++;
        continue;
      }

      if (selected === q.correct_answer) {
        correctCount++;
        rawScore += 1.0;
      } else {
        wrongCount++;
        rawScore -= negMark;
      }
    }

    const totalQuestions = questions.length;
    const accuracy = totalQuestions > 0 ? (correctCount / totalQuestions) * 100.0 : 0.0;
    const finalScore = Math.max(0.0, Math.round(rawScore * 100) / 100);
    const roundedAccuracy = Math.round(accuracy * 100) / 100;
    const attemptId = `ATT_${Date.now()}_${user.id.slice(0, 6)}`;
    const nowIso = new Date().toISOString();

    // 4. Save Attempt Record into public.attempts
    const { data: attempt, error: attemptError } = await adminClient
      .from("attempts")
      .insert({
        id: attemptId,
        user_id: user.id,
        test_id: testId,
        answers,
        start_time: body.startTime || nowIso,
        end_time: body.endTime || nowIso,
        time_taken_seconds: Math.max(0, Math.round(timeTakenSeconds || 0)),
        score: finalScore,
        accuracy: roundedAccuracy,
        is_tournament: Boolean(body.isTournament ?? test.is_tournament),
        status: "completed",
        created_at: nowIso,
      })
      .select("id")
      .single();

    if (attemptError) {
      return new Response(JSON.stringify({ error: "Failed to persist attempt record", details: attemptError.message }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    return new Response(
      JSON.stringify({
        success: true,
        attemptId: attempt.id,
        score: finalScore,
        accuracy: roundedAccuracy,
        totalQuestions,
        correctCount,
        wrongCount,
        skippedCount,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (err: any) {
    return new Response(JSON.stringify({ error: err.message || "Internal server error" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
