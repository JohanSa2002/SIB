-- Congela las cuentas ADMIN: desde la app o la API nadie puede crear otro admin,
-- ni siquiera un admin o la service_role. En una emergencia se hace desde el panel
-- o el SQL Editor de Supabase (rol postgres).
BEGIN;

-- Sin SECURITY DEFINER a propósito: current_user debe ser el rol que hace la petición.
CREATE OR REPLACE FUNCTION public.lock_admin_accounts()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path = public
AS $function$
BEGIN
    IF current_user IN ('anon', 'authenticated', 'service_role') AND new.role = 'ADMIN' THEN
        -- Un admin existente puede seguir editando su fila, pero no se puede
        -- insertar uno, ascender a alguien ni traspasar la fila a otra cuenta.
        IF TG_OP = 'INSERT' THEN
            RAISE EXCEPTION 'No se pueden crear cuentas de administrador' USING ERRCODE = '42501';
        ELSIF old.role IS DISTINCT FROM new.role OR old.id IS DISTINCT FROM new.id THEN
            RAISE EXCEPTION 'No se pueden crear cuentas de administrador' USING ERRCODE = '42501';
        END IF;
    END IF;
    RETURN new;
END;
$function$;

DROP TRIGGER IF EXISTS lock_admin_accounts ON public.users;
CREATE TRIGGER lock_admin_accounts
    BEFORE INSERT OR UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION public.lock_admin_accounts();

COMMIT;
