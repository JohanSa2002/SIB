
-- Crear ruta Boquete → David con una secuencia
DO $$
DECLARE
  r_id UUID;
  stop_data RECORD;
  i INT := 0;
BEGIN

-- Insertar ruta
INSERT INTO routes (name, description, origin_city, destination_city, distance_km, estimated_duration_minutes, color, direction, status)
VALUES ('Boquete → David', 'Ruta de transporte público de Boquete a David', 'Boquete', 'David', 65, 90, '#F9A825', 'outbound', 'ACTIVE')
RETURNING id INTO r_id;

-- Insertar paradas y route_stops en orden
FOR stop_data IN
  SELECT name, lat, lng, city, stype FROM (VALUES
    ('Parada Parque Boquete',        8.7761339, -82.4319146, 'Boquete', 'TERMINAL'),
    ('P. Bruña',                     8.7776410, -82.4323392, 'Boquete', 'REGULAR'),
    ('P. Supermercado Rey',          8.7686159, -82.4332742, 'Boquete', 'REGULAR'),
    ('P. La Casa de las Baterías',   8.7642113, -82.4340483, 'Boquete', 'REGULAR'),
    ('P. Entrada Volcancito',        8.7569239, -82.4319717, 'Boquete', 'REGULAR'),
    ('P. Villa La Paz',              8.7541861, -82.4319421, 'Boquete', 'REGULAR'),
    ('P. Terpel Alto Boquete',       8.7520448, -82.4321570, 'Boquete', 'REGULAR'),
    ('P. Mini Super Alto Dorado',    8.7501263, -82.4323243, 'Boquete', 'REGULAR'),
    ('P. BTA',                       8.7454749, -82.4327219, 'Boquete', 'REGULAR'),
    ('P. Plaza San Francisco',       8.7385414, -82.4333623, 'Boquete', 'REGULAR'),
    ('P. Escuela Alto Boquete',      8.7323328, -82.4339251, 'Boquete', 'REGULAR'),
    ('P. 10',                        8.7294966, -82.4343391, 'Boquete', 'REGULAR'),
    ('P. 11',                        8.7274836, -82.4351574, 'Boquete', 'REGULAR'),
    ('P. MercaMax',                  8.7256556, -82.4361731, 'Boquete', 'REGULAR'),
    ('P. Seminario',                 8.7218764, -82.4382628, 'Boquete', 'REGULAR'),
    ('P. Instituto Guadalupano',     8.7198897, -82.4393897, 'Boquete', 'REGULAR'),
    ('P. Texaco Alto Boquete',       8.7157583, -82.4416617, 'Boquete', 'REGULAR'),
    ('P.16',                         8.7144522, -82.4423790, 'Boquete', 'REGULAR'),
    ('P. 17',                        8.7123681, -82.4435214, 'Boquete', 'REGULAR'),
    ('P. Hogar Trisker',             8.6972634, -82.4485308, 'Boquete', 'REGULAR'),
    ('P. 20',                        8.6873215, -82.4513056, 'Boquete', 'REGULAR'),
    ('P. Entrada de Caldera',        8.6677249, -82.4464655, 'Dolega',  'REGULAR'),
    ('P. Los Molinos',               8.6589562, -82.4420550, 'Dolega',  'REGULAR'),
    ('P. Isabella Gardens',          8.6576460, -82.4413630, 'Dolega',  'REGULAR'),
    ('P.24',                         8.6471196, -82.4365581, 'Dolega',  'REGULAR'),
    ('P. Johny Woodland',            8.6431851, -82.4347209, 'Dolega',  'REGULAR'),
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
    ('Terminal de Buses David',      8.4334255, -82.4231136, 'David',   'TERMINAL')
  ) AS t(name, lat, lng, city, stype)
LOOP
  DECLARE sid UUID;
  BEGIN
    INSERT INTO bus_stops (name, latitude, longitude, city, stop_type, has_shelter, has_seating, is_accessible)
    VALUES (stop_data.name, stop_data.lat, stop_data.lng, stop_data.city, stop_data.stype::stoptype, false, false, false)
    RETURNING id INTO sid;

    INSERT INTO route_stops (route_id, stop_id, stop_order, travel_time_minutes, stop_delay_minutes, is_pickup_point, is_dropoff_point)
    VALUES (r_id, sid, i, ROUND((90.0/60)*i)::INT, 0, true, true);

    i := i + 1;
  END;
END LOOP;

RAISE NOTICE 'Ruta Boquete → David: % paradas', i;
END $$;
;
