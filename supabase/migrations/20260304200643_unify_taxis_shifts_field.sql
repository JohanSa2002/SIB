
-- 1. Agregar columna shifts (array) si no existe ya
ALTER TABLE taxis ADD COLUMN IF NOT EXISTS shifts text[] DEFAULT '{}';

-- 2. Agregar columna vehicle_type si no existe
ALTER TABLE taxis ADD COLUMN IF NOT EXISTS vehicle_type text;

-- 3. Agregar columna is_accessible si no existe
ALTER TABLE taxis ADD COLUMN IF NOT EXISTS is_accessible boolean DEFAULT false;

-- 4. Migrar datos existentes: si tienen `shift` (string), copiarlos a `shifts` (array)
--    Solo actualizar donde shifts está vacío pero shift tiene valor
UPDATE taxis
SET shifts = ARRAY[shift]
WHERE (shifts IS NULL OR shifts = '{}')
  AND shift IS NOT NULL
  AND shift <> '';

-- 5. No eliminamos shift todavia por compatibilidad con codigo legacy en producción
;
