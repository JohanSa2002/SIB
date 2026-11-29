-- Cierra la escalada de privilegios sobre public.users. Antes cualquiera podía
-- volverse ADMIN de tres formas:
--   1. Enviando role = 'ADMIN' en los metadatos al registrarse.
--   2. Actualizando la columna role de su propia fila.
--   3. Insertando filas directamente (la política de INSERT permitía todo).
-- Los roles DRIVER, PROMOTER y ADMIN ahora solo los asigna un admin
-- (o el panel / SQL Editor de Supabase).
BEGIN;

-- 1. El registro siempre crea un PASSENGER: raw_user_meta_data lo controla el cliente
CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = public
AS $function$
BEGIN
    -- Limpia filas huérfanas con el mismo correo, nunca las de una cuenta existente
    DELETE FROM public.users u
    WHERE u.email = new.email
      AND u.id <> new.id
      AND NOT EXISTS (SELECT 1 FROM auth.users a WHERE a.id = u.id);

    INSERT INTO public.users (id, email, full_name, role, auto_location, profile_photo_url)
    VALUES (
        new.id,
        new.email,
        COALESCE(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', new.email, 'Usuario'),
        'PASSENGER'::public.userrole,
        COALESCE((new.raw_user_meta_data->>'auto_location')::boolean, false),
        COALESCE(new.raw_user_meta_data->>'avatar_url', new.raw_user_meta_data->>'picture')
    )
    ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        profile_photo_url = EXCLUDED.profile_photo_url,
        updated_at = NOW();

    RETURN new;
EXCEPTION WHEN OTHERS THEN
    -- No bloquear el registro: inserción mínima
    INSERT INTO public.users (id, email, full_name, role)
    VALUES (new.id, new.email, COALESCE(new.email, 'Usuario'), 'PASSENGER'::public.userrole)
    ON CONFLICT (id) DO NOTHING;
    RETURN new;
END;
$function$;

-- 2. Un usuario puede editar su perfil, pero no sus privilegios.
-- Sin SECURITY DEFINER a propósito: current_user debe ser el rol que hace la petición.
CREATE OR REPLACE FUNCTION public.protect_user_privileges()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path = public
AS $function$
BEGIN
    IF current_user IN ('anon', 'authenticated')
       AND NOT public.is_admin()
       AND (new.id, new.email, new.role, new.is_active, new.is_verified)
           IS DISTINCT FROM (old.id, old.email, old.role, old.is_active, old.is_verified)
    THEN
        RAISE EXCEPTION 'No tienes permiso para modificar estos campos' USING ERRCODE = '42501';
    END IF;
    RETURN new;
END;
$function$;

DROP TRIGGER IF EXISTS protect_user_privileges ON public.users;
CREATE TRIGGER protect_user_privileges
    BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION public.protect_user_privileges();

-- 3. El trigger de registro es SECURITY DEFINER y no necesita esta política.
-- Los admins siguen pudiendo insertar con "Admins full access".
DROP POLICY IF EXISTS "Allow trigger insert on users" ON public.users;

COMMIT;
