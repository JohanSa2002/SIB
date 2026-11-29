-- Add date fields for activities in the businesses table
ALTER TABLE businesses
  ADD COLUMN IF NOT EXISTS start_date DATE,
  ADD COLUMN IF NOT EXISTS end_date DATE;

-- Index for date range queries
CREATE INDEX IF NOT EXISTS idx_businesses_start_date ON businesses (start_date);;
