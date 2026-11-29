-- Distinguish businesses from activities in the same table
ALTER TABLE businesses
  ADD COLUMN IF NOT EXISTS record_type TEXT NOT NULL DEFAULT 'activity';

-- Index for common filter
CREATE INDEX IF NOT EXISTS idx_businesses_record_type ON businesses (record_type);
CREATE INDEX IF NOT EXISTS idx_businesses_parent ON businesses (parent_business_id);

-- Update existing records: 
-- In this app, existing records with "Turismo" category are considered activities.
-- If any record had a category like 'Restaurante' or 'Hotel', we would set it to 'business'.
-- For now, all existing ones ('Turismo') will stay as 'activity' via the default value.
-- However, we can explicitly set 'business' for anything that might be considered a parent/physical place if we had more info.
-- Given the current data, 'activity' is correct for 'Discover' visibility.
;
