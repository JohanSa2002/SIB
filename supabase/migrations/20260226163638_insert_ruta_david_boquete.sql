
DO $$
DECLARE r_id UUID; stop_data RECORD; i INT := 0; sid UUID;
BEGIN
INSERT INTO routes (name, description, origin_city, destination_city, distance_km, estimated_duration_minutes, color, direction, status)
VALUES ('David → Boquete', 'Ruta de transporte público de David a Boquete', 'David', 'Boquete', 65, 90, '#E53935', 'inbound', 'ACTIVE')
RETURNING id INTO r_id;

FOR stop_data IN SELECT name, lat, lng, city, stype FROM (VALUES
    ('Parada Parque Boquete',        8.7764706, -82.4324993, 'Boquete', 'TERMINAL'),
    ('P. Supermercado Rey',          8.7688041, -82.4332474, 'Boquete', 'REGULAR'),
    ('P. Entrada Volcancito',        8.7569716, -82.4317303, 'Boquete', 'REGULAR'),
    ('P. Villa La Paz',              8.7543505, -82.4316283, 'Boquete', 'REGULAR'),
    ('P. Terpel Alto Boquete',       8.7520024, -82.4318432, 'Boquete', 'REGULAR'),
    ('P. Mini Super Alto Dorado',    8.7500574, -82.4320427, 'Boquete', 'REGULAR'),
    ('P. BTA',                       8.7451912, -82.4324671, 'Boquete', 'REGULAR'),
    ('P. Plaza San Francisco',       8.7382538, -82.4330994, 'Boquete', 'REGULAR'),
    ('P. Escuela Alto Boquete',      8.7321499, -82.4336354, 'Boquete', 'REGULAR'),
    ('P. 10',                        8.7293230, -82.4340776, 'Boquete', 'REGULAR'),
    ('P. 11',                        8.7275817, -82.4348154, 'Boquete', 'REGULAR'),
    ('P. MercaMax',                  8.7255787, -82.4359451, 'Boquete', 'REGULAR'),
    ('P. Seminario',                 8.7218976, -82.4379503, 'Boquete', 'REGULAR'),
    ('P. Instituto Guadalupano',     8.7197081, -82.4391483, 'Boquete', 'REGULAR'),
    ('P. UNACHI Boquete',            8.7165669, -82.4408624, 'Boquete', 'REGULAR'),
    ('P.16',                         8.7139392, -82.4423294, 'Boquete', 'REGULAR'),
    ('P. 17',                        8.7122196, -82.4433471, 'Boquete', 'REGULAR'),
    ('P. Hogar Trisker',             8.6969771, -82.4484517, 'Boquete', 'REGULAR'),
    ('P. 20',                        8.6874249, -82.4510803, 'Boquete', 'REGULAR'),
    ('P. Entrada de Caldera',        8.6678999, -82.4462348, 'Dolega',  'REGULAR'),
    ('P. Los Molinos',               8.6588979, -82.4417667, 'Dolega',  'REGULAR'),
    ('P. Isabella Gardens',          8.6577004, -82.4411605, 'Dolega',  'REGULAR'),
    ('P.24',                         8.6472681, -82.4363596, 'Dolega',  'REGULAR'),
    ('P. Johny Woodland',            8.6433880, -82.4345935, 'Dolega',  'REGULAR'),
    ('P. AIB',                       8.6277337, -82.4276677, 'Dolega',  'REGULAR'),
    ('P.27',                         8.6233007, -82.4256370, 'Dolega',  'REGULAR'),
    ('P. Pomarrosa',                 8.6201558, -82.4242288, 'Dolega',  'REGULAR'),
    ('P.29',                         8.6171078, -82.4232463, 'Dolega',  'REGULAR'),
    ('P.30',                         8.6144144, -82.4230377, 'Dolega',  'REGULAR'),
    ('P. 31',                        8.6102291, -82.4228095, 'Dolega',  'REGULAR'),
    ('P. 32',                        8.6005179, -82.4214315, 'Dolega',  'REGULAR'),
    ('P. 33',                        8.5986961, -82.4203193, 'Dolega',  'REGULAR'),
    ('P. 34',                        8.5912165, -82.4217292, 'Dolega',  'REGULAR'),
    ('P. 35',                        8.5845479, -82.4231253, 'Dolega',  'REGULAR'),
    ('P. Cruce Potrerillos',         8.5776900, -82.4231685, 'Dolega',  'REGULAR'),
    ('P. El Caño',                   8.5748124, -82.4216494, 'Dolega',  'REGULAR'),
    ('P. Dolega',                    8.5658017, -82.4164746, 'Dolega',  'TERMINAL'),
    ('P. El Flor',                   8.5516692, -82.4189188, 'Dolega',  'REGULAR'),
    ('P. El Pinar',                  8.5459771, -82.4223015, 'Dolega',  'REGULAR'),
    ('P. Minsa Capsi',               8.5429442, -82.4243477, 'Dolega',  'REGULAR'),
    ('P. 42',                        8.5412119, -82.4254903, 'Dolega',  'REGULAR'),
    ('P. Santa Rosa',                8.5329260, -82.4303573, 'David',   'REGULAR'),
    ('P. 44',                        8.5257512, -82.4296329, 'David',   'REGULAR'),
    ('P. Nuevo Horizonte',           8.5213744, -82.4286613, 'David',   'REGULAR'),
    ('P. Complejo',                  8.5048915, -82.4252679, 'David',   'REGULAR'),
    ('P. 47',                        8.5001668, -82.4254367, 'David',   'REGULAR'),
    ('P. 48',                        8.4982055, -82.4256986, 'David',   'REGULAR'),
    ('P. El Cruce',                  8.4950193, -82.4258182, 'David',   'REGULAR'),
    ('P. Vella Vista',               8.4919557, -82.4251941, 'David',   'REGULAR'),
    ('P. Portachuelo',               8.4760137, -82.4203751, 'David',   'REGULAR'),
    ('P. Portachuelo Vieja',         8.4753297, -82.4207535, 'David',   'REGULAR'),
    ('P. CONSA',                     8.4552186, -82.4208551, 'David',   'REGULAR'),
    ('P. Jorón',                     8.4518258, -82.4213057, 'David',   'REGULAR'),
    ('P. Santa Cruz',                8.4503436, -82.4215317, 'David',   'REGULAR'),
    ('P. Terronal',                  8.4461515, -82.4213680, 'David',   'REGULAR'),
    ('P. Super Barú Interamericana', 8.4445115, -82.4221416, 'David',   'REGULAR'),
    ('P.58',                         8.4425849, -82.4219213, 'David',   'REGULAR'),
    ('P. 59',                        8.4383833, -82.4221902, 'David',   'REGULAR'),
    ('P.60',                         8.4354830, -82.4210185, 'David',   'REGULAR'),
    ('Terminal de Buses David',      8.4334255, -82.4231136, 'David',   'TERMINAL'),
    ('P. Plaza Los Senderos',        8.7735660, -82.4326270, 'Boquete', 'REGULAR'),
    ('P. 70',                        8.6960095, -82.4488575, 'Boquete', 'REGULAR'),
    ('P. 71',                        8.7179038, -82.4401640, 'Boquete', 'REGULAR'),
    ('P. 72',                        8.7248711, -82.4363221, 'Boquete', 'REGULAR'),
    ('P. 73',                        8.7537618, -82.4316805, 'Boquete', 'REGULAR'),
    ('P. 74',                        8.7603977, -82.4339589, 'Boquete', 'REGULAR'),
    ('P. Casa de las Baterías',      8.7643730, -82.4338472, 'Boquete', 'REGULAR'),
    ('P. Ent. Rincón',               8.5322854, -82.4210570, 'David',   'REGULAR'),
    ('P. 66',                        8.5344038, -82.4207780, 'David',   'REGULAR'),
    ('P. El Pinar (D>B)',            8.5472523, -82.4190910, 'Dolega',  'REGULAR'),
    ('P. El Flor (D>B)',             8.5511350, -82.4185404, 'Dolega',  'REGULAR'),
    ('P. 69',                        8.5584545, -82.4151901, 'Dolega',  'REGULAR')
  ) AS t(name, lat, lng, city, stype)
LOOP
  INSERT INTO bus_stops (name, latitude, longitude, city, stop_type, has_shelter, has_seating, is_accessible)
  VALUES (stop_data.name, stop_data.lat, stop_data.lng, stop_data.city, stop_data.stype::stoptype, false, false, false)
  RETURNING id INTO sid;
  INSERT INTO route_stops (route_id, stop_id, stop_order, travel_time_minutes, stop_delay_minutes, is_pickup_point, is_dropoff_point)
  VALUES (r_id, sid, i, ROUND((90.0/70)*i)::INT, 0, true, true);
  i := i + 1;
END LOOP;
RAISE NOTICE 'Ruta David → Boquete: % paradas', i;
END $$;
;
