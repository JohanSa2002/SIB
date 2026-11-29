-- CREATE STORAGE BUCKET
INSERT INTO storage.buckets (id, name, public) 
VALUES ('uploads', 'uploads', true)
ON CONFLICT (id) DO NOTHING;

-- STORAGE POLICIES
CREATE POLICY "Public Read Access" 
ON storage.objects FOR SELECT 
USING ( bucket_id = 'uploads' );

CREATE POLICY "Authenticated Users Insert" 
ON storage.objects FOR INSERT 
WITH CHECK ( bucket_id = 'uploads' AND auth.role() = 'authenticated' );

CREATE POLICY "Authenticated Users Update" 
ON storage.objects FOR UPDATE 
USING ( bucket_id = 'uploads' AND auth.role() = 'authenticated' );

CREATE POLICY "Authenticated Users Delete" 
ON storage.objects FOR DELETE 
USING ( bucket_id = 'uploads' AND auth.role() = 'authenticated' );
;
