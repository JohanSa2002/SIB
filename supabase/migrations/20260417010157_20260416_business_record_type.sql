-- Distinguish businesses from activities in the same table
ALTER TABLE businesses
  ADD COLUMN IF NOT EXISTS record_type TEXT NOT NULL DEFAULT 'activity';

-- Index for common filter
CREATE INDEX IF NOT EXISTS idx_businesses_record_type ON businesses (record_type);
CREATE INDEX IF NOT EXISTS idx_businesses_parent ON businesses (parent_business_id);
;
