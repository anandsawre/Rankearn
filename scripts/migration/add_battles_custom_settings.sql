-- Add custom room configuration columns to public.battles
ALTER TABLE public.battles
ADD COLUMN IF NOT EXISTS subject VARCHAR(100),
ADD COLUMN IF NOT EXISTS question_count INTEGER,
ADD COLUMN IF NOT EXISTS timer_seconds INTEGER;
