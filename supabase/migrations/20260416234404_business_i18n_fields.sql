-- Add English translation fields to businesses table
ALTER TABLE businesses
  ADD COLUMN IF NOT EXISTS name_en TEXT,
  ADD COLUMN IF NOT EXISTS description_en TEXT,
  ADD COLUMN IF NOT EXISTS supplier_description_en TEXT;;
