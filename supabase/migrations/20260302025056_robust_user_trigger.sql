-- Migración para hacer el trigger de creación de usuarios más robusto
CREATE OR REPLACE FUNCTION public.handle_new_user() 
RETURNS TRIGGER AS $$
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

    INSERT INTO public.users (id, email, full_name, role, auto_location)
    VALUES (
        new.id, 
        new.email, 
        COALESCE(new.raw_user_meta_data->>'full_name', new.email, 'Usuario'),
        role_val,
        COALESCE((new.raw_user_meta_data->>'auto_location')::boolean, false)
    )
    ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        role = EXCLUDED.role,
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
$$ LANGUAGE plpgsql SECURITY DEFINER;
;
