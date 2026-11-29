-- Add recurrence and time fields for activities
ALTER TABLE businesses
  ADD COLUMN IF NOT EXISTS activity_type TEXT NOT NULL DEFAULT 'once',
  ADD COLUMN IF NOT EXISTS recurrence_day INTEGER,  -- 0=Sun, 1=Mon ... 6=Sat (only for weekly)
  ADD COLUMN IF NOT EXISTS start_time TIME,         -- e.g. 09:00
  ADD COLUMN IF NOT EXISTS end_time TIME;           -- e.g. 17:00

-- activity_type: 'once' | 'weekly'
-- recurrence_day: null for 'once', 0-6 for 'weekly'
-- end_date on weekly = expiry date (stop showing after this date)
;
