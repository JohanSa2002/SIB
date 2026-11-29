-- Permisos de archivos, perfiles de conductor, cupones y funciones de base de datos.
BEGIN;

-- 1. Archivos: antes cualquier usuario registrado podía subir, reemplazar o borrar
-- cualquier objeto de "uploads". Ahora solo un admin, salvo la foto de perfil propia
-- (profiles/<uid>-<fecha>.<ext>).
UPDATE storage.buckets
SET file_size_limit = 15728640, -- 15 MB, el mismo tope que muestra el editor
    allowed_mime_types = ARRAY[
        'image/jpeg', 'image/png', 'image/webp', 'image/avif', 'image/gif', 'image/heic', 'image/heif',
        'video/mp4', 'video/webm', 'video/quicktime'
    ]
WHERE id = 'uploads';

DROP POLICY IF EXISTS "Authenticated Users Insert" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated Users Update" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated Users Delete" ON storage.objects;

DROP POLICY IF EXISTS "Admins manage uploads" ON storage.objects;
CREATE POLICY "Admins manage uploads" ON storage.objects FOR ALL TO authenticated
    USING (bucket_id = 'uploads' AND public.is_admin())
    WITH CHECK (bucket_id = 'uploads' AND public.is_admin());

DROP POLICY IF EXISTS "Users manage own profile photo" ON storage.objects;
CREATE POLICY "Users manage own profile photo" ON storage.objects FOR ALL TO authenticated
    USING (bucket_id = 'uploads' AND name LIKE 'profiles/' || (SELECT auth.uid())::text || '-%')
    WITH CHECK (bucket_id = 'uploads' AND name LIKE 'profiles/' || (SELECT auth.uid())::text || '-%');

-- 2. Perfiles de conductor: contienen la cédula, dejan de ser públicos
DROP POLICY IF EXISTS "Public Read" ON public.driver_profiles;

DROP POLICY IF EXISTS "Drivers view own profile" ON public.driver_profiles;
CREATE POLICY "Drivers view own profile" ON public.driver_profiles FOR SELECT TO authenticated
    USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Admins full access" ON public.driver_profiles;
CREATE POLICY "Admins full access" ON public.driver_profiles FOR ALL
    USING (public.is_admin());

-- 3. Cupones: el usuario solo puede reclamar y ver los suyos; canjearlos es del admin
DROP POLICY IF EXISTS "Users can manage own coupons" ON public.user_coupons;
DROP POLICY IF EXISTS "Users can view own coupons" ON public.user_coupons;

CREATE POLICY "Users can view own coupons" ON public.user_coupons FOR SELECT TO authenticated
    USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users can claim coupons" ON public.user_coupons;
CREATE POLICY "Users can claim coupons" ON public.user_coupons FOR INSERT TO authenticated
    WITH CHECK (
        user_id = (SELECT auth.uid())
        AND status = 'claimed'
        AND redeemed_at IS NULL
        AND EXISTS (
            SELECT 1 FROM public.coupons c
            WHERE c.id = coupon_id
              AND c.is_active
              AND (c.valid_from IS NULL OR c.valid_from <= now())
              -- valid_until se guarda como fecha: vale durante todo ese día en Panamá
              AND (c.valid_until IS NULL OR c.valid_until::date >= (now() AT TIME ZONE 'America/Panama')::date)
        )
    );

DROP POLICY IF EXISTS "Admins full access" ON public.user_coupons;
CREATE POLICY "Admins full access" ON public.user_coupons FOR ALL
    USING (public.is_admin());

-- El código de canje lo genera el servidor, no el cliente
CREATE OR REPLACE FUNCTION public.set_redemption_code()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path = public
AS $function$
BEGIN
    IF current_user IN ('anon', 'authenticated') THEN
        new.redemption_code := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
        new.claimed_at := now();
    END IF;
    RETURN new;
END;
$function$;

DROP TRIGGER IF EXISTS set_redemption_code ON public.user_coupons;
CREATE TRIGGER set_redemption_code
    BEFORE INSERT ON public.user_coupons
    FOR EACH ROW EXECUTE FUNCTION public.set_redemption_code();

-- 4. Avisos del analizador de Supabase
ALTER FUNCTION public.is_admin() SET search_path = public;
-- Es una función de trigger: nadie necesita llamarla desde la API
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;

COMMIT;
