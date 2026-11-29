
DO $$
DECLARE r_id UUID; stop_data RECORD; i INT := 0; sid UUID;
BEGIN
INSERT INTO routes (name, description, origin_city, destination_city, distance_km, estimated_duration_minutes, color, direction, status)
VALUES ('Caldera → David', 'Ruta de transporte público de Caldera a David', 'Caldera', 'David', 55, 75, '#8E24AA', 'outbound', 'ACTIVE')
RETURNING id INTO r_id;

FOR stop_data IN SELECT name, lat, lng, city, stype FROM (VALUES
    ('P. Vía La Estrella',           8.6623636, -82.3643095, 'Caldera', 'TERMINAL'),
    ('P. Mercadito You',             8.6596170, -82.3693378, 'Caldera', 'REGULAR'),
    ('P. Parque Hercilia Samudio',   8.6585931, -82.3713713, 'Caldera', 'REGULAR'),
    ('P. 47 Caldera',                8.6565684, -82.3751424, 'Caldera', 'REGULAR'),
    ('P. 46 Caldera',                8.6559353, -82.3772655, 'Caldera', 'REGULAR'),
    ('P. Iglesia Caldera',           8.6528035, -82.3823114, 'Caldera', 'REGULAR'),
    ('P. Villa Alto Boquete 4',      8.6660748, -82.4257239, 'Caldera', 'REGULAR'),
    ('P. Villa Alto Boquete 3',      8.6668357, -82.4271414, 'Caldera', 'REGULAR'),
    ('P. Villa Alto Boquete 1',      8.6675410, -82.4288313, 'Caldera', 'REGULAR'),
    ('P. Entrada de Caldera (C>D)',  8.6677249, -82.4464655, 'Dolega',  'REGULAR'),
    ('P. Los Molinos (C>D)',         8.6589562, -82.4420550, 'Dolega',  'REGULAR'),
    ('P. Isabella Gardens (C>D)',    8.6576460, -82.4413630, 'Dolega',  'REGULAR'),
    ('P.24 (C>D)',                   8.6471196, -82.4365581, 'Dolega',  'REGULAR'),
    ('P. Johny Woodland (C>D)',      8.6431851, -82.4347209, 'Dolega',  'REGULAR'),
    ('P. AIB (C>D)',                 8.6277337, -82.4276677, 'Dolega',  'REGULAR'),
    ('P.27 (C>D)',                   8.6233007, -82.4256370, 'Dolega',  'REGULAR'),
    ('P. Pomarrosa (C>D)',           8.6201558, -82.4242288, 'Dolega',  'REGULAR'),
    ('P.29 (C>D)',                   8.6171078, -82.4232463, 'Dolega',  'REGULAR'),
    ('P.30 (C>D)',                   8.6144144, -82.4230377, 'Dolega',  'REGULAR'),
    ('P. 31 (C>D)',                  8.6102291, -82.4228095, 'Dolega',  'REGULAR'),
    ('P. 32 (C>D)',                  8.6005179, -82.4214315, 'Dolega',  'REGULAR'),
    ('P. 33 (C>D)',                  8.5986961, -82.4203193, 'Dolega',  'REGULAR'),
    ('P. 34 (C>D)',                  8.5912165, -82.4217292, 'Dolega',  'REGULAR'),
    ('P. 35 (C>D)',                  8.5845479, -82.4231253, 'Dolega',  'REGULAR'),
    ('P. Cruce Potrerillos (C>D)',   8.5776900, -82.4231685, 'Dolega',  'REGULAR'),
    ('P. El Caño (C>D)',             8.5748124, -82.4216494, 'Dolega',  'REGULAR'),
    ('P. Dolega (C>D)',              8.5658017, -82.4164746, 'Dolega',  'TERMINAL'),
    ('P. El Flor (C>D)',             8.5516692, -82.4189188, 'Dolega',  'REGULAR'),
    ('P. El Pinar (C>D)',            8.5459771, -82.4223015, 'Dolega',  'REGULAR'),
    ('P. Minsa Capsi (C>D)',         8.5429442, -82.4243477, 'Dolega',  'REGULAR'),
    ('P. 42 (C>D)',                  8.5412119, -82.4254903, 'Dolega',  'REGULAR'),
    ('P. Santa Rosa (C>D)',          8.5329260, -82.4303573, 'David',   'REGULAR'),
    ('P. 44 (C>D)',                  8.5257512, -82.4296329, 'David',   'REGULAR'),
    ('P. Nuevo Horizonte (C>D)',     8.5213744, -82.4286613, 'David',   'REGULAR'),
    ('P. Complejo (C>D)',            8.5048915, -82.4252679, 'David',   'REGULAR'),
    ('P. 47 (C>D)',                  8.5001668, -82.4254367, 'David',   'REGULAR'),
    ('P. 48 (C>D)',                  8.4982055, -82.4256986, 'David',   'REGULAR'),
    ('P. El Cruce (C>D)',            8.4950193, -82.4258182, 'David',   'REGULAR'),
    ('P. Vella Vista (C>D)',         8.4919557, -82.4251941, 'David',   'REGULAR'),
    ('P. Portachuelo (C>D)',         8.4760137, -82.4203751, 'David',   'REGULAR'),
    ('P. Portachuelo Vieja (C>D)',   8.4753297, -82.4207535, 'David',   'REGULAR'),
    ('P. CONSA (C>D)',               8.4552186, -82.4208551, 'David',   'REGULAR'),
    ('P. Jorón (C>D)',               8.4518258, -82.4213057, 'David',   'REGULAR'),
    ('P. Santa Cruz (C>D)',          8.4503436, -82.4215317, 'David',   'REGULAR'),
    ('P. Terronal (C>D)',            8.4461515, -82.4213680, 'David',   'REGULAR'),
    ('P. Super Barú Interamericana (C>D)', 8.4445115, -82.4221416, 'David', 'REGULAR'),
    ('P.58 (C>D)',                   8.4425849, -82.4219213, 'David',   'REGULAR'),
    ('P. 59 (C>D)',                  8.4383833, -82.4221902, 'David',   'REGULAR'),
    ('P.60 (C>D)',                   8.4354830, -82.4210185, 'David',   'REGULAR'),
    ('Terminal de Buses David (C>D)',8.4334255, -82.4231136, 'David',   'TERMINAL')
  ) AS t(name, lat, lng, city, stype)
LOOP
  INSERT INTO bus_stops (name, latitude, longitude, city, stop_type, has_shelter, has_seating, is_accessible)
  VALUES (stop_data.name, stop_data.lat, stop_data.lng, stop_data.city, stop_data.stype::stoptype, false, false, false)
  RETURNING id INTO sid;
  INSERT INTO route_stops (route_id, stop_id, stop_order, travel_time_minutes, stop_delay_minutes, is_pickup_point, is_dropoff_point)
  VALUES (r_id, sid, i, ROUND((75.0/50)*i)::INT, 0, true, true);
  i := i + 1;
END LOOP;
RAISE NOTICE 'Ruta Caldera → David: % paradas', i;
END $$;
;
