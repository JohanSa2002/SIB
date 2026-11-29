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
$function$;;
