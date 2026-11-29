
-- Agregar parada de inicio y fin explícitas a la tabla routes
ALTER TABLE routes
    ADD COLUMN IF NOT EXISTS origin_stop_id UUID REFERENCES bus_stops(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS destination_stop_id UUID REFERENCES bus_stops(id) ON DELETE SET NULL;

-- Intentar poblar automáticamente desde las paradas con stop_order mínimo y máximo
-- Esto puede ser impreciso en rutas con datos invertidos, pero sirve de punto de partida
UPDATE routes r SET
    origin_stop_id = (
        SELECT rs.stop_id FROM route_stops rs
        WHERE rs.route_id = r.id
        ORDER BY rs.stop_order ASC
        LIMIT 1
    ),
    destination_stop_id = (
        SELECT rs.stop_id FROM route_stops rs
        WHERE rs.route_id = r.id
        ORDER BY rs.stop_order DESC
        LIMIT 1
    )
WHERE origin_stop_id IS NULL;
;
