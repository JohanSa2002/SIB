-- Missing indexes on the hottest read path: MapView polls ETA every 15s via
-- useETA.ts, hitting route_stops/bus_schedules by these FK columns.
-- Postgres does not auto-index foreign keys.
CREATE INDEX IF NOT EXISTS idx_route_stops_route_id ON route_stops (route_id);
CREATE INDEX IF NOT EXISTS idx_route_stops_stop_id ON route_stops (stop_id);
CREATE INDEX IF NOT EXISTS idx_bus_schedules_route_id ON bus_schedules (route_id);
