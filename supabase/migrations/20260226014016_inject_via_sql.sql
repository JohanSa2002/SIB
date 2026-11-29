INSERT INTO public.routes (name, origin_city, destination_city, distance_km, estimated_duration_minutes, average_speed_kmh, color, direction, status) VALUES
('Boquete - David', 'Boquete', 'David', 38.0, 55, 40.0, '#FEE715', 'outbound', 'ACTIVE'),
('David - Boquete', 'David', 'Boquete', 38.0, 55, 40.0, '#FEE715', 'inbound', 'ACTIVE'),
('Caldera - David', 'Caldera', 'David', 55.0, 75, 44.0, '#4CAF50', 'outbound', 'ACTIVE'),
('David - Caldera', 'David', 'Caldera', 55.0, 75, 44.0, '#4CAF50', 'inbound', 'ACTIVE'),
('Boquete - Caldera', 'Boquete', 'Caldera', 22.0, 35, 38.0, '#2196F3', 'outbound', 'ACTIVE'),
('Caldera - Boquete', 'Caldera', 'Boquete', 22.0, 35, 38.0, '#2196F3', 'inbound', 'ACTIVE')
ON CONFLICT (name) DO NOTHING;
;
