-- ============================================================================
-- Rankearn PRO Activation Atomic Server-Authoritative RPC
-- Deducts 5,000 coins, sets subscription_status = 'premium' for 30 days,
-- and records a 'pro_upgrade' spend ledger entry in public.wallet_transactions.
-- ============================================================================

-- 1. Allow 'pro_upgrade' in public.wallet_transactions.category CHECK constraint
ALTER TABLE public.wallet_transactions
  DROP CONSTRAINT IF EXISTS wallet_transactions_category_check;

ALTER TABLE public.wallet_transactions
  ADD CONSTRAINT wallet_transactions_category_check
  CHECK (
    (category)::text = ANY (
      (ARRAY[
        'top_up'::character varying,
        'tournament_entry'::character varying,
        'tournament_prize'::character varying,
        'contest_entry'::character varying,
        'battle_entry'::character varying,
        'battle_win'::character varying,
        'battle_refund'::character varying,
        'reward'::character varying,
        'admin_credit'::character varying,
        'referral'::character varying,
        'spin_wheel'::character varying,
        'unlock_test'::character varying,
        'withdrawal'::character varying,
        'pro_upgrade'::character varying
      ])::text[]
    )
  );

-- 2. Atomic PRO activation RPC (enforces server-side price & row lock)
CREATE OR REPLACE FUNCTION public.fn_activate_pro()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_cost CONSTANT BIGINT := 5000;
  v_duration CONSTANT INTERVAL := INTERVAL '30 days';
  v_profile public.profiles%ROWTYPE;
  v_new_balance BIGINT;
  v_new_end_date TIMESTAMPTZ;
  v_tx_id VARCHAR(64);
BEGIN
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object(
      'success', false,
      'message', 'Authentication required. Please log in again.'
    );
  END IF;

  -- Lock profile row to prevent race conditions / double-charges
  SELECT *
    INTO v_profile
    FROM public.profiles
   WHERE id = v_uid
   FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object(
      'success', false,
      'message', 'User profile not found.'
    );
  END IF;

  -- Prevent double charge if PRO is already active
  IF v_profile.subscription_status = 'premium'
     AND (v_profile.subscription_end_date IS NULL OR v_profile.subscription_end_date > now()) THEN
    RETURN jsonb_build_object(
      'success', false,
      'message', 'Your Rankearn PRO membership is already active.'
    );
  END IF;

  IF COALESCE(v_profile.coins, 0) < v_cost THEN
    RETURN jsonb_build_object(
      'success', false,
      'message', 'Insufficient coins. You need 5,000 coins to activate PRO.'
    );
  END IF;

  v_new_balance := v_profile.coins - v_cost;
  v_new_end_date := timezone('utc'::text, now()) + v_duration;
  v_tx_id := 'TXN_PRO_' || (EXTRACT(EPOCH FROM clock_timestamp()) * 1000000)::BIGINT::TEXT;

  UPDATE public.profiles
     SET coins = v_new_balance,
         total_spent = COALESCE(total_spent, 0) + v_cost,
         subscription_status = 'premium',
         subscription_end_date = v_new_end_date,
         updated_at = timezone('utc'::text, now())
   WHERE id = v_uid
   RETURNING * INTO v_profile;

  INSERT INTO public.wallet_transactions (
    id,
    user_id,
    amount,
    type,
    category,
    reference_id,
    title,
    balance_after,
    created_at
  ) VALUES (
    v_tx_id,
    v_uid,
    -v_cost,
    'spend',
    'pro_upgrade',
    v_tx_id,
    'Rankearn PRO Pass (30 Days)',
    v_new_balance,
    timezone('utc'::text, now())
  );

  RETURN jsonb_build_object(
    'success', true,
    'message', 'Rankearn PRO activated for 30 days!',
    'transaction_id', v_tx_id,
    'new_balance', v_new_balance,
    'subscription_status', 'premium',
    'subscription_end_date', v_new_end_date,
    'profile', to_jsonb(v_profile)
  );
END;
$$;

REVOKE ALL ON FUNCTION public.fn_activate_pro() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.fn_activate_pro() FROM anon;
GRANT EXECUTE ON FUNCTION public.fn_activate_pro() TO authenticated;
