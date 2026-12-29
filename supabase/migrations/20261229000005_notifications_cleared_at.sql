-- ====================================================================
-- 20261229000005_notifications_cleared_at.sql
-- Cross-device Clear All for notifications:
--   - Stores a single timestamp on public.profiles
--   - NEVER modifies public.notifications rows (read_by / clicks stay untouched)
--   - Lets fetchNotifications filter server-side (actually reduces DB reads/egress)
-- ====================================================================

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS notifications_cleared_at TIMESTAMPTZ;

CREATE OR REPLACE FUNCTION public.clear_user_notifications()
RETURNS TIMESTAMPTZ
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_now TIMESTAMPTZ := timezone('utc'::text, now());
BEGIN
  IF v_uid IS NULL THEN
    RETURN NULL;
  END IF;

  UPDATE public.profiles
  SET notifications_cleared_at = v_now
  WHERE id = v_uid;

  RETURN v_now;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.clear_user_notifications() FROM public, anon;
GRANT EXECUTE ON FUNCTION public.clear_user_notifications() TO authenticated;
