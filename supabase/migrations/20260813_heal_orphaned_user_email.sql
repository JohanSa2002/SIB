-- handle_new_user() resolvía conflictos de inserción solo por `id`
-- (ON CONFLICT (id)), pero public.users.email también es UNIQUE. Si una fila
-- de auth.users se borra sin borrar su fila correspondiente en public.users
-- (p.ej. limpieza manual o reset de datos), ese email queda huérfano: al
-- registrarse de nuevo, Supabase Auth crea un auth.users con un id distinto
-- (ya validó que el email no pertenece a ninguna cuenta viva), y el INSERT
-- del trigger choca contra el email único de la fila huérfana. El bloque
-- EXCEPTION de respaldo hace el mismo INSERT y choca otra vez, así que el
-- error se propaga y Supabase Auth devuelve "Database error saving new
-- user", dejando al usuario sin sesión iniciada.
--
-- Fix: antes de insertar, borramos cualquier fila con el mismo email pero
-- id distinto. Es seguro porque auth.users ya garantizó que ese email no
-- pertenece a ninguna cuenta activa, así que esa fila es necesariamente un
-- perfil huérfano inalcanzable.
CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    role_val public.userrole;
BEGIN
    role_val := CASE
        WHEN (new.raw_user_meta_data->>'role') = 'ADMIN' THEN 'ADMIN'::public.userrole
        WHEN (new.raw_user_meta_data->>'role') = 'DRIVER' THEN 'DRIVER'::public.userrole
        WHEN (new.raw_user_meta_data->>'role') = 'PROMOTER' THEN 'PROMOTER'::public.userrole
        ELSE 'PASSENGER'::public.userrole
    END;

    DELETE FROM public.users WHERE email = new.email AND id <> new.id;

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
    INSERT INTO public.users (id, email, full_name, role)
    VALUES (new.id, new.email, COALESCE(new.email, 'Usuario'), 'PASSENGER'::public.userrole)
    ON CONFLICT (id) DO NOTHING;
    RETURN new;
END;
$function$;
