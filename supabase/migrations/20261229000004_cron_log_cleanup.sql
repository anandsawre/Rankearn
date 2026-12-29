-- ====================================================================
-- 20261229000004_cron_log_cleanup.sql
-- Keeps cron.job_run_details small on Supabase Free Tier by deleting
-- execution logs older than 7 days every Sunday at 03:00 UTC.
-- Does NOT touch public.notifications or any scheduled notifications.
-- ====================================================================

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
    BEGIN
      PERFORM cron.unschedule('cleanup-cron-job-run-details');
    EXCEPTION WHEN OTHERS THEN END;

    PERFORM cron.schedule(
      'cleanup-cron-job-run-details',
      '0 3 * * 0',
      $cmd$DELETE FROM cron.job_run_details WHERE end_time < now() - interval '7 days';$cmd$
    );
  END IF;
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'cron log cleanup setup notice: %', SQLERRM;
END $$;
