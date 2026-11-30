-- ============================================================================
-- Rankearn Dynamic Real-Time Multiplayer Arena & Lobby Migration
-- Zero-loss dynamic prize pool (90% prize pool / 10% platform fee),
-- 45s waiting lobby with min-player check & instant auto-refund.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.multiplayer_arenas (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL DEFAULT 'Maha GK Clash',
  subject TEXT NOT NULL DEFAULT 'General Knowledge & Science',
  entry_fee INTEGER NOT NULL DEFAULT 50,
  min_players INTEGER NOT NULL DEFAULT 3,
  max_players INTEGER NOT NULL DEFAULT 50,
  question_count INTEGER NOT NULL DEFAULT 5,
  timer_seconds INTEGER NOT NULL DEFAULT 15,
  commission_percent INTEGER NOT NULL DEFAULT 10,
  question_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
  status TEXT NOT NULL DEFAULT 'waiting', -- waiting | live | completed | cancelled
  lobby_expires_at TIMESTAMPTZ NOT NULL,
  started_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.multiplayer_participants (
  arena_id TEXT NOT NULL REFERENCES public.multiplayer_arenas(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  player_name TEXT NOT NULL DEFAULT 'Player',
  entry_paid INTEGER NOT NULL DEFAULT 0,
  score INTEGER NOT NULL DEFAULT 0,
  correct_count INTEGER NOT NULL DEFAULT 0,
  answered_count INTEGER NOT NULL DEFAULT 0,
  finished BOOLEAN NOT NULL DEFAULT false,
  refunded BOOLEAN NOT NULL DEFAULT false,
  prize_won INTEGER NOT NULL DEFAULT 0,
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  finished_at TIMESTAMPTZ,
  PRIMARY KEY (arena_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_mp_arenas_status_expires
  ON public.multiplayer_arenas (status, entry_fee, lobby_expires_at);

CREATE INDEX IF NOT EXISTS idx_mp_participants_arena_score
  ON public.multiplayer_participants (arena_id, score DESC, finished_at ASC);

ALTER TABLE public.multiplayer_arenas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.multiplayer_participants ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "mp_arenas_select_auth" ON public.multiplayer_arenas;
CREATE POLICY "mp_arenas_select_auth"
  ON public.multiplayer_arenas FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "mp_participants_select_auth" ON public.multiplayer_participants;
CREATE POLICY "mp_participants_select_auth"
  ON public.multiplayer_participants FOR SELECT
  TO authenticated
  USING (true);

-- ----------------------------------------------------------------------------
-- Helper: Join (or create) a waiting multiplayer arena atomically
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.join_multiplayer_arena(
  p_title TEXT DEFAULT 'Maha GK Clash',
  p_subject TEXT DEFAULT 'General Knowledge & Science',
  p_entry_fee INTEGER DEFAULT 50,
  p_min_players INTEGER DEFAULT 3,
  p_max_players INTEGER DEFAULT 50,
  p_question_count INTEGER DEFAULT 5,
  p_timer_seconds INTEGER DEFAULT 15,
  p_commission_percent INTEGER DEFAULT 10,
  p_player_name TEXT DEFAULT 'Player'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_arena RECORD;
  v_arena_id TEXT;
  v_q_ids JSONB;
  v_player_count INTEGER;
  v_coins INTEGER;
  v_new_balance INTEGER;
  v_already_joined BOOLEAN := false;
  v_total_collected INTEGER;
  v_prize_pool INTEGER;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  -- Try to find an open waiting arena with available slots
  SELECT a.*
    INTO v_arena
    FROM public.multiplayer_arenas a
   WHERE a.status = 'waiting'
     AND a.entry_fee = p_entry_fee
     AND a.lobby_expires_at > now()
     AND (
       SELECT COUNT(*) FROM public.multiplayer_participants p
       WHERE p.arena_id = a.id AND p.refunded = false
     ) < a.max_players
   ORDER BY a.created_at ASC
   LIMIT 1
   FOR UPDATE OF a SKIP LOCKED;

  IF v_arena.id IS NULL THEN
    -- Pick random active questions from battle_questions
    SELECT COALESCE(jsonb_agg(q.id), '[]'::jsonb)
      INTO v_q_ids
      FROM (
        SELECT id FROM public.battle_questions
        WHERE COALESCE(is_archived, false) = false
        ORDER BY random()
        LIMIT GREATEST(p_question_count, 1)
      ) q;

    IF jsonb_array_length(v_q_ids) = 0 THEN
      RAISE EXCEPTION 'No active battle questions available';
    END IF;

    v_arena_id := 'mp_' || (extract(epoch FROM now()) * 1000)::bigint || '_' || substr(md5(random()::text), 1, 4);

    INSERT INTO public.multiplayer_arenas (
      id, title, subject, entry_fee, min_players, max_players,
      question_count, timer_seconds, commission_percent,
      question_ids, status, lobby_expires_at
    ) VALUES (
      v_arena_id, p_title, p_subject, p_entry_fee, p_min_players, p_max_players,
      p_question_count, p_timer_seconds, p_commission_percent,
      v_q_ids, 'waiting', now() + interval '45 seconds'
    )
    RETURNING * INTO v_arena;
  END IF;

  -- Check if user already joined this arena
  SELECT EXISTS (
    SELECT 1 FROM public.multiplayer_participants
    WHERE arena_id = v_arena.id AND user_id = v_uid AND refunded = false
  ) INTO v_already_joined;

  IF NOT v_already_joined THEN
    IF v_arena.entry_fee > 0 THEN
      SELECT coins INTO v_coins
        FROM public.profiles
       WHERE id = v_uid
       FOR UPDATE;

      IF COALESCE(v_coins, 0) < v_arena.entry_fee THEN
        RAISE EXCEPTION 'Insufficient coins (% < %)', COALESCE(v_coins, 0), v_arena.entry_fee;
      END IF;

      v_new_balance := v_coins - v_arena.entry_fee;
      UPDATE public.profiles SET coins = v_new_balance WHERE id = v_uid;

      INSERT INTO public.wallet_transactions (
        id, user_id, amount, type, category, reference_id, title, balance_after, created_at
      ) VALUES (
        'TXN_MP_ENT_' || (extract(epoch FROM now()) * 1000)::bigint || '_' || substr(md5(v_uid::text), 1, 4),
        v_uid,
        -v_arena.entry_fee,
        'spend',
        'battle_entry',
        v_arena.id,
        'Entry Fee: ' || v_arena.title,
        v_new_balance,
        now()
      );
    END IF;

    INSERT INTO public.multiplayer_participants (
      arena_id, user_id, player_name, entry_paid
    ) VALUES (
      v_arena.id, v_uid, COALESCE(NULLIF(trim(p_player_name), ''), 'Player'), v_arena.entry_fee
    )
    ON CONFLICT (arena_id, user_id) DO UPDATE
      SET refunded = false,
          entry_paid = EXCLUDED.entry_paid,
          player_name = EXCLUDED.player_name,
          joined_at = now();
  END IF;

  SELECT COUNT(*), COALESCE(SUM(entry_paid), 0)
    INTO v_player_count, v_total_collected
    FROM public.multiplayer_participants
   WHERE arena_id = v_arena.id AND refunded = false;

  -- Auto-start immediately if max_players reached
  IF v_player_count >= v_arena.max_players AND v_arena.status = 'waiting' THEN
    UPDATE public.multiplayer_arenas
       SET status = 'live', started_at = now()
     WHERE id = v_arena.id
     RETURNING * INTO v_arena;
  END IF;

  v_prize_pool := FLOOR(v_total_collected * (100 - v_arena.commission_percent) / 100.0);

  RETURN jsonb_build_object(
    'arena_id', v_arena.id,
    'status', v_arena.status,
    'lobby_expires_at', v_arena.lobby_expires_at,
    'player_count', v_player_count,
    'min_players', v_arena.min_players,
    'max_players', v_arena.max_players,
    'entry_fee', v_arena.entry_fee,
    'commission_percent', v_arena.commission_percent,
    'total_collected', v_total_collected,
    'prize_pool', v_prize_pool,
    'question_ids', v_arena.question_ids
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- Helper: Leave waiting lobby cleanly with instant 100% coin refund
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.leave_multiplayer_arena(p_arena_id TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_arena RECORD;
  v_part RECORD;
  v_coins INTEGER;
  v_new_balance INTEGER;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT * INTO v_arena FROM public.multiplayer_arenas WHERE id = p_arena_id FOR UPDATE;
  IF v_arena.id IS NULL THEN
    RETURN jsonb_build_object('refunded', false);
  END IF;

  IF v_arena.status <> 'waiting' THEN
    RETURN jsonb_build_object('refunded', false, 'reason', 'Arena already started');
  END IF;

  SELECT * INTO v_part
    FROM public.multiplayer_participants
   WHERE arena_id = p_arena_id AND user_id = v_uid AND refunded = false
   FOR UPDATE;

  IF v_part.user_id IS NULL THEN
    RETURN jsonb_build_object('refunded', false);
  END IF;

  UPDATE public.multiplayer_participants
     SET refunded = true
   WHERE arena_id = p_arena_id AND user_id = v_uid;

  IF v_part.entry_paid > 0 THEN
    SELECT coins INTO v_coins FROM public.profiles WHERE id = v_uid FOR UPDATE;
    v_new_balance := COALESCE(v_coins, 0) + v_part.entry_paid;
    UPDATE public.profiles SET coins = v_new_balance WHERE id = v_uid;

    INSERT INTO public.wallet_transactions (
      id, user_id, amount, type, category, reference_id, title, balance_after, created_at
    ) VALUES (
      'TXN_MP_REF_' || (extract(epoch FROM now()) * 1000)::bigint || '_' || substr(md5(v_uid::text), 1, 4),
      v_uid,
      v_part.entry_paid,
      'earn',
      'battle_refund',
      p_arena_id,
      'Refund: Left Multiplayer Lobby',
      v_new_balance,
      now()
    );
  END IF;

  RETURN jsonb_build_object('refunded', true, 'amount', v_part.entry_paid);
END;
$$;

-- ----------------------------------------------------------------------------
-- Helper: Poll & advance waiting lobby (starts if min_players met, else refunds all)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.check_and_advance_multiplayer_lobby(p_arena_id TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_arena RECORD;
  v_part RECORD;
  v_player_count INTEGER;
  v_total_collected INTEGER;
  v_prize_pool INTEGER;
  v_coins INTEGER;
  v_new_balance INTEGER;
  v_participants JSONB;
BEGIN
  SELECT * INTO v_arena FROM public.multiplayer_arenas WHERE id = p_arena_id FOR UPDATE;
  IF v_arena.id IS NULL THEN
    RAISE EXCEPTION 'Arena not found';
  END IF;

  SELECT COUNT(*), COALESCE(SUM(entry_paid), 0)
    INTO v_player_count, v_total_collected
    FROM public.multiplayer_participants
   WHERE arena_id = p_arena_id AND refunded = false;

  IF v_arena.status = 'waiting' AND (now() >= v_arena.lobby_expires_at OR v_player_count >= v_arena.max_players) THEN
    IF v_player_count >= v_arena.min_players THEN
      UPDATE public.multiplayer_arenas
         SET status = 'live', started_at = now()
       WHERE id = p_arena_id
       RETURNING * INTO v_arena;
    ELSE
      -- Not enough real players: cancel & auto-refund everyone
      UPDATE public.multiplayer_arenas
         SET status = 'cancelled'
       WHERE id = p_arena_id
       RETURNING * INTO v_arena;

      FOR v_part IN
        SELECT * FROM public.multiplayer_participants
        WHERE arena_id = p_arena_id AND refunded = false
      LOOP
        UPDATE public.multiplayer_participants
           SET refunded = true
         WHERE arena_id = p_arena_id AND user_id = v_part.user_id;

        IF v_part.entry_paid > 0 THEN
          SELECT coins INTO v_coins FROM public.profiles WHERE id = v_part.user_id FOR UPDATE;
          v_new_balance := COALESCE(v_coins, 0) + v_part.entry_paid;
          UPDATE public.profiles SET coins = v_new_balance WHERE id = v_part.user_id;

          INSERT INTO public.wallet_transactions (
            id, user_id, amount, type, category, reference_id, title, balance_after, created_at
          ) VALUES (
            'TXN_MP_CAN_' || (extract(epoch FROM now()) * 1000)::bigint || '_' || substr(md5(v_part.user_id::text), 1, 4),
            v_part.user_id,
            v_part.entry_paid,
            'earn',
            'battle_refund',
            p_arena_id,
            'Refund: Not enough players in Multiplayer Lobby',
            v_new_balance,
            now()
          );
        END IF;
      END LOOP;
    END IF;
  END IF;

  v_prize_pool := FLOOR(v_total_collected * (100 - v_arena.commission_percent) / 100.0);

  SELECT COALESCE(jsonb_agg(
    jsonb_build_object(
      'user_id', p.user_id,
      'player_name', p.player_name,
      'score', p.score,
      'correct_count', p.correct_count,
      'answered_count', p.answered_count,
      'finished', p.finished,
      'prize_won', p.prize_won
    ) ORDER BY p.score DESC, p.finished_at ASC NULLS LAST, p.joined_at ASC
  ), '[]'::jsonb)
    INTO v_participants
    FROM public.multiplayer_participants p
   WHERE p.arena_id = p_arena_id AND p.refunded = false;

  RETURN jsonb_build_object(
    'arena_id', v_arena.id,
    'status', v_arena.status,
    'lobby_expires_at', v_arena.lobby_expires_at,
    'seconds_remaining', GREATEST(0, FLOOR(extract(epoch FROM (v_arena.lobby_expires_at - now())))::integer),
    'player_count', v_player_count,
    'min_players', v_arena.min_players,
    'max_players', v_arena.max_players,
    'total_collected', v_total_collected,
    'prize_pool', v_prize_pool,
    'participants', v_participants
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- Helper: Sync player's real-time score during live match
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.sync_multiplayer_score(
  p_arena_id TEXT,
  p_score INTEGER,
  p_correct_count INTEGER,
  p_answered_count INTEGER,
  p_finished BOOLEAN DEFAULT false
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
BEGIN
  IF v_uid IS NULL THEN
    RETURN;
  END IF;

  UPDATE public.multiplayer_participants
     SET score = p_score,
         correct_count = p_correct_count,
         answered_count = p_answered_count,
         finished = p_finished,
         finished_at = CASE WHEN p_finished AND finished_at IS NULL THEN now() ELSE finished_at END
   WHERE arena_id = p_arena_id AND user_id = v_uid AND refunded = false;
END;
$$;

-- ----------------------------------------------------------------------------
-- Helper: Finalize arena & distribute dynamic prize pool safely (idempotent)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.finalize_multiplayer_arena(p_arena_id TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_arena RECORD;
  v_player_count INTEGER;
  v_total_collected INTEGER;
  v_prize_pool INTEGER;
  v_rank INTEGER := 0;
  v_part RECORD;
  v_prize INTEGER;
  v_max_winner_rank INTEGER;
  v_rest_slots INTEGER;
  v_coins INTEGER;
  v_earned INTEGER;
  v_new_balance INTEGER;
  v_results JSONB;
BEGIN
  SELECT * INTO v_arena FROM public.multiplayer_arenas WHERE id = p_arena_id FOR UPDATE;
  IF v_arena.id IS NULL THEN
    RAISE EXCEPTION 'Arena not found';
  END IF;

  SELECT COUNT(*), COALESCE(SUM(entry_paid), 0)
    INTO v_player_count, v_total_collected
    FROM public.multiplayer_participants
   WHERE arena_id = p_arena_id AND refunded = false;

  v_prize_pool := FLOOR(v_total_collected * (100 - v_arena.commission_percent) / 100.0);

  IF v_arena.status = 'live' THEN
    UPDATE public.multiplayer_arenas SET status = 'completed' WHERE id = p_arena_id;

    FOR v_part IN
      SELECT * FROM public.multiplayer_participants
      WHERE arena_id = p_arena_id AND refunded = false
      ORDER BY score DESC, finished_at ASC NULLS LAST, joined_at ASC
    LOOP
      v_rank := v_rank + 1;
      v_prize := 0;

      IF v_player_count = 1 THEN
        IF v_rank = 1 THEN v_prize := v_prize_pool; END IF;
      ELSIF v_player_count = 2 THEN
        IF v_rank = 1 THEN v_prize := FLOOR(v_prize_pool * 0.60);
        ELSIF v_rank = 2 THEN v_prize := FLOOR(v_prize_pool * 0.40);
        END IF;
      ELSIF v_player_count <= 9 THEN
        IF v_rank = 1 THEN v_prize := FLOOR(v_prize_pool * 0.50);
        ELSIF v_rank = 2 THEN v_prize := FLOOR(v_prize_pool * 0.30);
        ELSIF v_rank = 3 THEN v_prize := FLOOR(v_prize_pool * 0.20);
        END IF;
      ELSE
        -- Up to Top 20 winners (capped at 50% of players for smaller lobbies)
        v_max_winner_rank := LEAST(GREATEST(FLOOR(v_player_count * 0.5)::integer, 3), 20);
        v_rest_slots := GREATEST(v_max_winner_rank - 3, 1);

        IF v_rank = 1 THEN
          v_prize := FLOOR(v_prize_pool * 0.25);
        ELSIF v_rank = 2 THEN
          v_prize := FLOOR(v_prize_pool * 0.15);
        ELSIF v_rank = 3 THEN
          v_prize := FLOOR(v_prize_pool * 0.10);
        ELSIF v_rank <= v_max_winner_rank THEN
          v_prize := FLOOR((v_prize_pool * 0.50) / v_rest_slots);
        END IF;
      END IF;

      IF v_prize > 0 THEN
        UPDATE public.multiplayer_participants
           SET prize_won = v_prize
         WHERE arena_id = p_arena_id AND user_id = v_part.user_id;

        SELECT coins, COALESCE(total_earned, 0)
          INTO v_coins, v_earned
          FROM public.profiles
         WHERE id = v_part.user_id
         FOR UPDATE;

        v_new_balance := COALESCE(v_coins, 0) + v_prize;
        UPDATE public.profiles
           SET coins = v_new_balance,
               total_earned = v_earned + v_prize
         WHERE id = v_part.user_id;

        INSERT INTO public.wallet_transactions (
          id, user_id, amount, type, category, reference_id, title, balance_after, created_at
        ) VALUES (
          'TXN_MP_WIN_' || (extract(epoch FROM now()) * 1000)::bigint || '_' || substr(md5(v_part.user_id::text), 1, 4),
          v_part.user_id,
          v_prize,
          'earn',
          'battle_win',
          p_arena_id,
          'Prize Won (#' || v_rank || '): ' || v_arena.title,
          v_new_balance,
          now()
        );
      END IF;
    END LOOP;
  END IF;

  SELECT COALESCE(jsonb_agg(
    jsonb_build_object(
      'user_id', p.user_id,
      'player_name', p.player_name,
      'score', p.score,
      'correct_count', p.correct_count,
      'answered_count', p.answered_count,
      'finished', p.finished,
      'prize_won', p.prize_won
    ) ORDER BY p.score DESC, p.finished_at ASC NULLS LAST, p.joined_at ASC
  ), '[]'::jsonb)
    INTO v_results
    FROM public.multiplayer_participants p
   WHERE p.arena_id = p_arena_id AND p.refunded = false;

  RETURN jsonb_build_object(
    'arena_id', p_arena_id,
    'status', 'completed',
    'player_count', v_player_count,
    'prize_pool', v_prize_pool,
    'participants', v_results
  );
END;
$$;
