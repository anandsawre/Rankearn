-- Add subject and chapter columns to battle_questions and chapter to battles
ALTER TABLE public.battle_questions
ADD COLUMN IF NOT EXISTS subject VARCHAR(100),
ADD COLUMN IF NOT EXISTS chapter VARCHAR(150);

-- Backfill subject from existing topic where subject is null/empty
UPDATE public.battle_questions
SET subject = topic
WHERE (subject IS NULL OR TRIM(subject) = '') AND topic IS NOT NULL AND TRIM(topic) <> '';

ALTER TABLE public.battles
ADD COLUMN IF NOT EXISTS chapter VARCHAR(150);
