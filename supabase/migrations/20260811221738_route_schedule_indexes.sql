CREATE INDEX IF NOT EXISTS idx_route_stops_route_id ON route_stops (route_id);
CREATE INDEX IF NOT EXISTS idx_route_stops_stop_id ON route_stops (stop_id);
CREATE INDEX IF NOT EXISTS idx_bus_schedules_route_id ON bus_schedules (route_id);;
