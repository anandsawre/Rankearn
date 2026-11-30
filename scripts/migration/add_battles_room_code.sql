-- Add room_code column to public.battles for private Custom Room matchmaking
ALTER TABLE public.battles
ADD COLUMN IF NOT EXISTS room_code VARCHAR(24);

CREATE INDEX IF NOT EXISTS idx_battles_room_code_waiting
ON public.battles (room_code)
WHERE status = 'waiting' AND room_code IS NOT NULL;
