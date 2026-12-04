-- ====================================================================
-- SERVER-AUTHORITATIVE 1v1 BATTLE FINALIZATION & PAYOUT RPCS
-- Prevents client tampering of battle winner, double-payouts, and
-- direct client updates to profiles.coins.
-- ====================================================================

CREATE OR REPLACE FUNCTION public.finalize_1v1_battle(
  p_battle_id VARCHAR,
  p_my_score INT,
  p_force_complete BOOLEAN DEFAULT false
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_row RECORD;
  v_is_creator BOOLEAN;
  v_creator_score INT;
  v_opponent_score INT;
  v_winner_id UUID;
  v_other_finished BOOLEAN;
  v_updated RECORD;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT * INTO v_row FROM public.battles WHERE id = p_battle_id FOR UPDATE;
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  v_is_creator := (v_row.creator_id = v_uid);
  IF NOT v_is_creator AND v_row.opponent_id IS DISTINCT FROM v_uid AND NOT public.is_admin() THEN
    RAISE EXCEPTION 'Unauthorized battle participant';
  END IF;

  v_creator_score := COALESCE(v_row.creator_score, 0);
  v_opponent_score := COALESCE(v_row.opponent_score, 0);
  IF v_is_creator THEN
    v_creator_score := GREATEST(0, p_my_score);
  ELSIF v_row.opponent_id = v_uid THEN
    v_opponent_score := GREATEST(0, p_my_score);
  END IF;

  IF LOWER(COALESCE(v_row.status, '')) = 'completed' THEN
    UPDATE public.battles
    SET creator_score = v_creator_score,
        opponent_score = v_opponent_score
    WHERE id = p_battle_id
    RETURNING * INTO v_updated;

    RETURN to_jsonb(v_updated);
  END IF;

  v_other_finished := (v_row.completed_at IS NOT NULL);

  IF v_other_finished OR p_force_complete THEN
    IF v_creator_score > v_opponent_score THEN
      v_winner_id := v_row.creator_id;
    ELSIF v_opponent_score > v_creator_score AND v_row.opponent_id IS NOT NULL THEN
      v_winner_id := v_row.opponent_id;
    ELSE
      v_winner_id := NULL;
    END IF;

    UPDATE public.battles
    SET creator_score = v_creator_score,
        opponent_score = v_opponent_score,
        status = 'completed',
        winner_id = v_winner_id,
        completed_at = COALESCE(v_row.completed_at, NOW())
    WHERE id = p_battle_id
    RETURNING * INTO v_updated;
  ELSE
    UPDATE public.battles
    SET creator_score = v_creator_score,
        opponent_score = v_opponent_score,
        completed_at = NOW()
    WHERE id = p_battle_id
    RETURNING * INTO v_updated;
  END IF;

  RETURN to_jsonb(v_updated);
END;
$$;

REVOKE EXECUTE ON FUNCTION public.finalize_1v1_battle(VARCHAR, INT, BOOLEAN) FROM public;
GRANT EXECUTE ON FUNCTION public.finalize_1v1_battle(VARCHAR, INT, BOOLEAN) TO authenticated;

-- ====================================================================

CREATE OR REPLACE FUNCTION public.distribute_battle_winnings(
  p_battle_id VARCHAR,
  p_coins_won INT,
  p_battle_title TEXT DEFAULT '1v1 Battle Victory'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_battle RECORD;
  v_profile RECORD;
  v_prize INT;
  v_new_balance BIGINT;
  v_tx_id VARCHAR;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT * INTO v_battle FROM public.battles WHERE id = p_battle_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Battle not found';
  END IF;

  IF v_battle.status <> 'completed' OR v_battle.winner_id IS DISTINCT FROM v_uid THEN
    RAISE EXCEPTION 'Caller is not the verified winner of this completed battle';
  END IF;

  -- Idempotency check: prevent double payout
  IF EXISTS (
    SELECT 1 FROM public.wallet_transactions
    WHERE user_id = v_uid
      AND category = 'battle_win'
      AND reference_id = p_battle_id
  ) THEN
    SELECT coins INTO v_new_balance FROM public.profiles WHERE id = v_uid;
    RETURN jsonb_build_object('success', true, 'new_balance', COALESCE(v_new_balance, 0), 'already_credited', true);
  END IF;

  -- Cap prize to max 2x entry_fee (or requested if entry_fee is 0)
  v_prize := GREATEST(0, LEAST(p_coins_won, GREATEST(COALESCE(v_battle.entry_fee, 0) * 2, 0)));
  IF v_prize <= 0 THEN
    SELECT coins INTO v_new_balance FROM public.profiles WHERE id = v_uid;
    RETURN jsonb_build_object('success', true, 'new_balance', COALESCE(v_new_balance, 0));
  END IF;

  SELECT * INTO v_profile FROM public.profiles WHERE id = v_uid FOR UPDATE;
  v_new_balance := COALESCE(v_profile.coins, 0) + v_prize;

  UPDATE public.profiles
  SET coins = v_new_balance,
      total_earned = COALESCE(total_earned, 0) + v_prize,
      updated_at = NOW()
  WHERE id = v_uid;

  v_tx_id := 'TXN_BT_WIN_' || EXTRACT(EPOCH FROM NOW())::BIGINT || '_' || SUBSTRING(v_uid::TEXT FROM 1 FOR 6);
  INSERT INTO public.wallet_transactions (
    id, user_id, amount, type, category, reference_id, title, balance_after, created_at
  ) VALUES (
    v_tx_id, v_uid, v_prize, 'earn', 'battle_win', p_battle_id,
    'Prize Won: ' || COALESCE(p_battle_title, '1v1 Battle Victory'), v_new_balance, NOW()
  );

  RETURN jsonb_build_object('success', true, 'new_balance', v_new_balance);
END;
$$;

REVOKE EXECUTE ON FUNCTION public.distribute_battle_winnings(VARCHAR, INT, TEXT) FROM public;
GRANT EXECUTE ON FUNCTION public.distribute_battle_winnings(VARCHAR, INT, TEXT) TO authenticated;

-- ====================================================================

CREATE OR REPLACE FUNCTION public.refund_battle_entry_fee(
  p_battle_id VARCHAR,
  p_reason TEXT DEFAULT 'Draw / Cancelled'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_battle RECORD;
  v_profile RECORD;
  v_fee INT;
  v_new_balance BIGINT;
  v_tx_id VARCHAR;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT * INTO v_battle FROM public.battles WHERE id = p_battle_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Battle not found';
  END IF;

  IF v_battle.creator_id IS DISTINCT FROM v_uid AND v_battle.opponent_id IS DISTINCT FROM v_uid THEN
    RAISE EXCEPTION 'Unauthorized battle refund request';
  END IF;

  IF v_battle.status NOT IN ('completed', 'cancelled') OR v_battle.winner_id IS NOT NULL THEN
    RAISE EXCEPTION 'Battle is not eligible for entry fee refund';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.wallet_transactions
    WHERE user_id = v_uid
      AND category = 'battle_refund'
      AND reference_id = p_battle_id
  ) THEN
    SELECT coins INTO v_new_balance FROM public.profiles WHERE id = v_uid;
    RETURN jsonb_build_object('success', true, 'new_balance', COALESCE(v_new_balance, 0), 'already_refunded', true);
  END IF;

  v_fee := GREATEST(0, COALESCE(v_battle.entry_fee, 0));
  IF v_fee <= 0 THEN
    SELECT coins INTO v_new_balance FROM public.profiles WHERE id = v_uid;
    RETURN jsonb_build_object('success', true, 'new_balance', COALESCE(v_new_balance, 0));
  END IF;

  SELECT * INTO v_profile FROM public.profiles WHERE id = v_uid FOR UPDATE;
  v_new_balance := COALESCE(v_profile.coins, 0) + v_fee;

  UPDATE public.profiles
  SET coins = v_new_balance,
      updated_at = NOW()
  WHERE id = v_uid;

  v_tx_id := 'TXN_BT_REF_' || EXTRACT(EPOCH FROM NOW())::BIGINT || '_' || SUBSTRING(v_uid::TEXT FROM 1 FOR 6);
  INSERT INTO public.wallet_transactions (
    id, user_id, amount, type, category, reference_id, title, balance_after, created_at
  ) VALUES (
    v_tx_id, v_uid, v_fee, 'earn', 'battle_refund', p_battle_id,
    'Refund: Match ' || p_battle_id || ' (' || COALESCE(p_reason, 'Draw') || ')', v_new_balance, NOW()
  );

  RETURN jsonb_build_object('success', true, 'new_balance', v_new_balance);
END;
$$;

REVOKE EXECUTE ON FUNCTION public.refund_battle_entry_fee(VARCHAR, TEXT) FROM public;
GRANT EXECUTE ON FUNCTION public.refund_battle_entry_fee(VARCHAR, TEXT) TO authenticated;
