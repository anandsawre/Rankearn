-- ====================================================================
-- 20261229000003_notifications_delivery_stats.sql
-- Adds real FCM delivery counters persisted by send-push Edge Function.
-- ====================================================================

ALTER TABLE public.notifications
  ADD COLUMN IF NOT EXISTS delivered_count INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS failed_count INT NOT NULL DEFAULT 0;
