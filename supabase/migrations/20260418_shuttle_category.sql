-- Add category field to shuttles table for filtering
ALTER TABLE shuttles 
  ADD COLUMN IF NOT EXISTS category TEXT DEFAULT 'all';

-- Set existing records to 'local' or 'all'
UPDATE shuttles SET category = 'all' WHERE category IS NULL;
