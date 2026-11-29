-- ====================================================================
-- ALLOW 'live' AND 'live_quiz' IN public.tests.test_mode
-- Fixes PostgrestException 23514:
-- "new row for relation tests violates check constraint tests_test_mode_check"
-- ====================================================================

ALTER TABLE public.tests
  DROP CONSTRAINT IF EXISTS tests_test_mode_check;

ALTER TABLE public.tests
  ADD CONSTRAINT tests_test_mode_check
  CHECK (
    (test_mode)::text = ANY (
      (ARRAY[
        'mock'::character varying,
        'sectional'::character varying,
        'previous-year'::character varying,
        'tournament'::character varying,
        'live'::character varying,
        'live_quiz'::character varying
      ])::text[]
    )
  );
