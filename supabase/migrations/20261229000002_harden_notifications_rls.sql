-- ====================================================================
-- 20261229000002_harden_notifications_rls.sql
-- P0/P1 Notification Security & Per-User Read Tracking Hardening:
--   1. Ensures status, scheduled_at, channel, action_label columns exist
--   2. Locks down RLS on public.notifications & public.user_device_tokens
--      (removes anon/OR-true data leak & client-side spoofed writes)
--   3. Fixes mark_notification_read so global broadcasts never flip
--      shared is_read = true for other users
--   4. Hardens increment_notification_clicks to visible notifications only
--   5. Updates process_scheduled_notifications to forward optional cron secret
-- ====================================================================

-- 1. Ensure schema columns used by apps & cron exist
ALTER TABLE public.notifications
  ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'sent',
  ADD COLUMN IF NOT EXISTS scheduled_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS channel VARCHAR(20) NOT NULL DEFAULT 'push',
  ADD COLUMN IF NOT EXISTS action_label VARCHAR(100);

CREATE INDEX IF NOT EXISTS idx_notifications_status_scheduled
  ON public.notifications(status, scheduled_at)
  WHERE status = 'scheduled';

-- 2. Lock down RLS on public.notifications
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view personal and global notifications" ON public.notifications;
DROP POLICY IF EXISTS "Public can view notifications" ON public.notifications;
DROP POLICY IF EXISTS "Admins can manage notifications" ON public.notifications;
DROP POLICY IF EXISTS "Allow notifications management" ON public.notifications;

-- Authenticated users can only see global broadcasts, their own notifications, or admin sees all
CREATE POLICY "Authenticated users view own or global notifications"
  ON public.notifications FOR SELECT
  TO authenticated
  USING (
    public.is_admin()
    OR (
      (status = 'sent' OR (status = 'scheduled' AND scheduled_at IS NOT NULL AND scheduled_at <= timezone('utc'::text, now())))
      AND (user_id = 'global' OR user_id = auth.uid()::text)
    )
  );

-- Only admins (or service_role bypassing RLS) can create, update, or delete notifications
CREATE POLICY "Admins insert notifications"
  ON public.notifications FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin());

CREATE POLICY "Admins update notifications"
  ON public.notifications FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "Admins delete notifications"
  ON public.notifications FOR DELETE
  TO authenticated
  USING (public.is_admin());

-- 3. Lock down RLS on public.user_device_tokens
ALTER TABLE public.user_device_tokens ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage own device tokens" ON public.user_device_tokens;
DROP POLICY IF EXISTS "Allow user device tokens management" ON public.user_device_tokens;

CREATE POLICY "Users select own device tokens or admin all"
  ON public.user_device_tokens FOR SELECT
  TO authenticated
  USING (user_id = auth.uid() OR public.is_admin());

CREATE POLICY "Users insert own device tokens"
  ON public.user_device_tokens FOR INSERT
  TO authenticated
  WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users update own device tokens"
  ON public.user_device_tokens FOR UPDATE
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users delete own device tokens"
  ON public.user_device_tokens FOR DELETE
  TO authenticated
  USING (user_id = auth.uid() OR public.is_admin());

-- 4. Fix mark_notification_read:
--    - Derives caller identity from auth.uid() (prevents spoofing other users)
--    - Global broadcasts ONLY append auth.uid() to read_by (NEVER flip shared is_read!)
--    - Personal notifications mark is_read = true for their own owner
CREATE OR REPLACE FUNCTION public.mark_notification_read(
  p_notification_id text,
  p_user_id uuid DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  IF v_uid IS NULL THEN
    RETURN;
  END IF;

  UPDATE public.notifications
  SET
    is_read = CASE
      WHEN user_id = v_uid::text THEN true
      ELSE is_read
    END,
    read_by = CASE
      WHEN read_by IS NULL THEN ARRAY[v_uid]
      WHEN NOT (v_uid = ANY(read_by)) THEN array_append(read_by, v_uid)
      ELSE read_by
    END
  WHERE id = p_notification_id
    AND (user_id = 'global' OR user_id = v_uid::text OR public.is_admin());
END;
$$;

REVOKE EXECUTE ON FUNCTION public.mark_notification_read(text, uuid) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.mark_notification_read(text, uuid) TO authenticated;

-- 5. Harden increment_notification_clicks (authenticated users on visible notifications only)
CREATE OR REPLACE FUNCTION public.increment_notification_clicks(p_notification_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  IF v_uid IS NULL THEN
    RETURN;
  END IF;

  UPDATE public.notifications
  SET clicks = clicks + 1
  WHERE id = p_notification_id
    AND (user_id = 'global' OR user_id = v_uid::text OR public.is_admin());
END;
$$;

REVOKE EXECUTE ON FUNCTION public.increment_notification_clicks(text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.increment_notification_clicks(text) TO authenticated;

-- 6. Scheduled cron processor forwards optional CRON_SECRET stored in Vault/DB settings
CREATE OR REPLACE FUNCTION public.process_scheduled_notifications()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  r RECORD;
  processed_count INT := 0;
  now_utc TIMESTAMPTZ := timezone('utc'::text, now());
  v_cron_secret TEXT;
  v_headers JSONB;
BEGIN
  -- Read CRON_SECRET from Supabase Vault first, fallback to app.settings.cron_secret
  BEGIN
    SELECT decrypted_secret INTO v_cron_secret
    FROM vault.decrypted_secrets
    WHERE name = 'cron_secret'
    ORDER BY updated_at DESC NULLS LAST, created_at DESC
    LIMIT 1;
  EXCEPTION WHEN OTHERS THEN
    v_cron_secret := NULL;
  END;

  IF v_cron_secret IS NULL OR v_cron_secret = '' THEN
    v_cron_secret := NULLIF(current_setting('app.settings.cron_secret', true), '');
  END IF;

  v_headers := CASE
    WHEN v_cron_secret IS NOT NULL THEN jsonb_build_object(
      'Content-Type', 'application/json',
      'x-cron-secret', v_cron_secret
    )
    ELSE jsonb_build_object('Content-Type', 'application/json')
  END;

  FOR r IN
    SELECT id, user_id, channel, title, message, image_url, target_segment, action_url, action_label, type
    FROM public.notifications
    WHERE status = 'scheduled'
      AND scheduled_at IS NOT NULL
      AND scheduled_at <= now_utc
  LOOP
    -- Mark sent & bump created_at so Realtime delivers active INSERT/transition
    UPDATE public.notifications
    SET status = 'sent',
        created_at = now_utc
    WHERE id = r.id;

    IF r.channel = 'push' THEN
      BEGIN
        PERFORM net.http_post(
          url := 'https://jybjomgwmabouahvvcuo.supabase.co/functions/v1/send-push',
          headers := v_headers,
          body := jsonb_build_object(
            'title', r.title,
            'body', r.message,
            'imageUrl', r.image_url,
            'userId', r.user_id,
            'targetTopic', CASE WHEN r.target_segment = 'all' THEN 'all_users' ELSE r.target_segment END,
            'targetSegment', r.target_segment,
            'actionUrl', COALESCE(r.action_url, '/tests'),
            'actionLabel', COALESCE(r.action_label, 'Open'),
            'notificationId', r.id,
            'data', jsonb_build_object(
              'type', r.type,
              'channel', r.channel,
              'action_label', COALESCE(r.action_label, '')
            )
          )
        );
      EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'pg_net push dispatch notice for %: %', r.id, SQLERRM;
      END;
    END IF;

    processed_count := processed_count + 1;
  END LOOP;

  RETURN jsonb_build_object('processed', processed_count, 'timestamp', now_utc);
END;
$$;
