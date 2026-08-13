-- handle_new_user() (ya endurecido por la migración remota "robust_user_trigger",
-- que nunca se bajó a este repo) solo leía `full_name`/`role`/`auto_location` de
-- raw_user_meta_data, que es el formato que pone signUp() por email/password.
-- Google OAuth via signInWithOAuth() usa otras llaves (`name` en vez de/además
-- de `full_name`, y `avatar_url`/`picture` para la foto), así que los usuarios
-- de Google quedaban sin foto de perfil. Se preserva intacta toda la lógica
-- existente (manejo de errores, ON CONFLICT, mapeo seguro de rol, auto_location)
-- y solo se agrega el fallback a las llaves de Google + profile_photo_url.
CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    role_val public.userrole;
BEGIN
    -- Mapeo seguro de roles para evitar errores de cast
    role_val := CASE
        WHEN (new.raw_user_meta_data->>'role') = 'ADMIN' THEN 'ADMIN'::public.userrole
        WHEN (new.raw_user_meta_data->>'role') = 'DRIVER' THEN 'DRIVER'::public.userrole
        WHEN (new.raw_user_meta_data->>'role') = 'PROMOTER' THEN 'PROMOTER'::public.userrole
        ELSE 'PASSENGER'::public.userrole
    END;

    INSERT INTO public.users (id, email, full_name, role, auto_location, profile_photo_url)
    VALUES (
        new.id,
        new.email,
        COALESCE(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', new.email, 'Usuario'),
        role_val,
        COALESCE((new.raw_user_meta_data->>'auto_location')::boolean, false),
        COALESCE(new.raw_user_meta_data->>'avatar_url', new.raw_user_meta_data->>'picture')
    )
    ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        role = EXCLUDED.role,
        profile_photo_url = EXCLUDED.profile_photo_url,
        updated_at = NOW();

    RETURN new;
EXCEPTION WHEN OTHERS THEN
    -- En caso de cualquier error, al menos permitimos que auth siga adelante (opcional)
    -- o registramos el error si tuviéramos tabla de logs.
    -- Por ahora, intentamos una inserción mínima para no bloquear el registro.
    INSERT INTO public.users (id, email, full_name, role)
    VALUES (new.id, new.email, COALESCE(new.email, 'Usuario'), 'PASSENGER'::public.userrole)
    ON CONFLICT (id) DO NOTHING;
    RETURN new;
END;
$function$
