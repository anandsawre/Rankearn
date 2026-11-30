-- Add is_archived flag to public.battle_questions for archiving battle questions
ALTER TABLE public.battle_questions
ADD COLUMN IF NOT EXISTS is_archived BOOLEAN NOT NULL DEFAULT false;

CREATE INDEX IF NOT EXISTS idx_battle_questions_active
ON public.battle_questions (is_archived, subject, chapter);
