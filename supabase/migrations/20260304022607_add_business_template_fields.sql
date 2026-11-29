-- Add new fields for the business template/mold system
ALTER TABLE businesses
  ADD COLUMN IF NOT EXISTS schedule       TEXT,           -- e.g. "Lun-Sáb 8am-10pm"
  ADD COLUMN IF NOT EXISTS whatsapp       TEXT,           -- WhatsApp number
  ADD COLUMN IF NOT EXISTS instagram      TEXT,           -- @handle or URL
  ADD COLUMN IF NOT EXISTS facebook       TEXT,           -- page URL or username
  ADD COLUMN IF NOT EXISTS gallery_images TEXT[] DEFAULT '{}'; -- array of storage URLs

COMMENT ON COLUMN businesses.schedule        IS 'Business hours text, e.g. Mon-Sat 8am-10pm';
COMMENT ON COLUMN businesses.whatsapp        IS 'WhatsApp contact number including country code';
COMMENT ON COLUMN businesses.instagram       IS 'Instagram handle or profile URL';
COMMENT ON COLUMN businesses.facebook        IS 'Facebook page URL or username';
COMMENT ON COLUMN businesses.gallery_images  IS 'Array of additional image URLs for the carousel';;
