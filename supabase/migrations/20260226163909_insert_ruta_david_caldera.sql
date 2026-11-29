
DO $$
DECLARE r_id UUID; stop_data RECORD; i INT := 0; sid UUID;
BEGIN
INSERT INTO routes (name, description, origin_city, destination_city, distance_km, estimated_duration_minutes, color, direction, status)
VALUES ('David → Caldera', 'Ruta de transporte público de David a Caldera', 'David', 'Caldera', 55, 75, '#F4511E', 'inbound', 'ACTIVE')
RETURNING id INTO r_id;

FOR stop_data IN SELECT name, lat, lng, city, stype FROM (VALUES
    ('P. Entrada de Caldera (D>C)',  8.6678999, -82.4462348, 'Dolega',  'REGULAR'),
    ('P. Los Molinos (D>C)',         8.6588979, -82.4417667, 'Dolega',  'REGULAR'),
    ('P. Isabella Gardens (D>C)',    8.6577004, -82.4411605, 'Dolega',  'REGULAR'),
    ('P.24 (D>C)',                   8.6472681, -82.4363596, 'Dolega',  'REGULAR'),
    ('P. Johny Woodland (D>C)',      8.6433880, -82.4345935, 'Dolega',  'REGULAR'),
    ('P. AIB (D>C)',                 8.6278080, -82.4274531, 'Dolega',  'REGULAR'),
    ('P.27 (D>C)',                   8.6234797, -82.4254989, 'Dolega',  'REGULAR'),
    ('P. Pomarrosa (D>C)',           8.6202619, -82.4239767, 'Dolega',  'REGULAR'),
    ('P.29 (D>C)',                   8.6169195, -82.4229218, 'Dolega',  'REGULAR'),
    ('P.30 (D>C)',                   8.6144011, -82.4228017, 'Dolega',  'REGULAR'),
    ('P. 31 (D>C)',                  8.6102530, -82.4225976, 'Dolega',  'REGULAR'),
    ('P. 32 (D>C)',                  8.6006107, -82.4211566, 'Dolega',  'REGULAR'),
    ('P. 33 (D>C)',                  8.5983885, -82.4200162, 'Dolega',  'REGULAR'),
    ('P. 34 (D>C)',                  8.5914154, -82.4213832, 'Dolega',  'REGULAR'),
    ('P. La Torre (D>C)',            8.5842058, -82.4229429, 'Dolega',  'REGULAR'),
    ('P. Fresas Gourmet (D>C)',      8.5785467, -82.4231551, 'Dolega',  'REGULAR'),
    ('P. El Caño (D>C)',             8.5746042, -82.4212994, 'Dolega',  'REGULAR'),
    ('P. Dolega (D>C)',              8.5658030, -82.4162278, 'Dolega',  'TERMINAL'),
    ('P. El Flor (D>C)',             8.5516692, -82.4189188, 'Dolega',  'REGULAR'),
    ('P. Complejo (D>C)',            8.5040506, -82.4246805, 'David',   'REGULAR'),
    ('P. 48 (D>C)',                  8.4978514, -82.4254706, 'David',   'REGULAR'),
    ('P. El Cruce (D>C)',            8.4948946, -82.4254776, 'David',   'REGULAR'),
    ('P. Vella Vista (D>C)',         8.4919557, -82.4251941, 'David',   'REGULAR'),
    ('P. Portachuelo (D>C)',         8.4759182, -82.4202329, 'David',   'REGULAR'),
    ('P. Portachuelo Vieja (D>C)',   8.4754650, -82.4204772, 'David',   'REGULAR'),
    ('P. CONSA (D>C)',               8.4552106, -82.4207317, 'David',   'REGULAR'),
    ('P. Jorón (D>C)',               8.4521084, -82.4211461, 'David',   'REGULAR'),
    ('P. Santa Cruz (D>C)',          8.4503250, -82.4213788, 'David',   'REGULAR'),
    ('P. Terronal (D>C)',            8.4462536, -82.4213439, 'David',   'REGULAR'),
    ('P. Super Barú Interamericana (D>C)', 8.4445818, -82.4221416, 'David', 'REGULAR'),
    ('P.58 (D>C)',                   8.4426552, -82.4218100, 'David',   'REGULAR'),
    ('P. 59 (D>C)',                  8.4388768, -82.4220722, 'David',   'REGULAR'),
    ('P.60 (D>C)',                   8.4357775, -82.4210319, 'David',   'REGULAR'),
    ('Terminal de Buses David (D>C)',8.4334255, -82.4231136, 'David',   'TERMINAL'),
    ('P. Premiun Center (D>C)',      8.5080045, -82.4242084, 'David',   'REGULAR'),
    ('P. Balmoral (D>C)',            8.5097514, -82.4239683, 'David',   'REGULAR'),
    ('P. Algarrobos (D>C)',          8.5116647, -82.4237289, 'David',   'REGULAR'),
    ('P. Forastero (D>C)',           8.5205980, -82.4225716, 'David',   'REGULAR'),
    ('P. Ave Gustavino (D>C)',       8.5259111, -82.4219091, 'David',   'REGULAR'),
    ('P. Ent. Rincón (D>C)',         8.5322854, -82.4210570, 'David',   'REGULAR'),
    ('P. 66 (D>C)',                  8.5344038, -82.4207780, 'David',   'REGULAR'),
    ('P. El Pinar (D>C)',            8.5472523, -82.4190910, 'Dolega',  'REGULAR'),
    ('P. El Flor (D>C-2)',           8.5511350, -82.4185404, 'Dolega',  'REGULAR'),
    ('P. 69 (D>C)',                  8.5584545, -82.4151901, 'Dolega',  'REGULAR'),
    ('P. Villa Alto Boquete 1 (D>C)',8.6675410, -82.4288313, 'Caldera', 'REGULAR'),
    ('P. Villa Alto Boquete 3 (D>C)',8.6668438, -82.4271677, 'Caldera', 'REGULAR'),
    ('P. Villa Alto Boquete 4 (D>C)',8.6660748, -82.4257239, 'Caldera', 'REGULAR'),
    ('P. Iglesia Caldera (D>C)',     8.6528035, -82.3823114, 'Caldera', 'REGULAR'),
    ('P. 45 (D>C)',                  8.6559353, -82.3772655, 'Caldera', 'REGULAR'),
    ('P. 47 (D>C final)',            8.6565959, -82.3751945, 'Caldera', 'REGULAR'),
    ('P. Parque Hercilia Samudio (D>C)', 8.6585719, -82.3713712, 'Caldera', 'REGULAR'),
    ('P. Mercadito You (D>C)',       8.6596151, -82.3693519, 'Caldera', 'REGULAR'),
    ('P. Vía La Estrella (D>C)',     8.6623761, -82.3642991, 'Caldera', 'TERMINAL')
  ) AS t(name, lat, lng, city, stype)
LOOP
  INSERT INTO bus_stops (name, latitude, longitude, city, stop_type, has_shelter, has_seating, is_accessible)
  VALUES (stop_data.name, stop_data.lat, stop_data.lng, stop_data.city, stop_data.stype::stoptype, false, false, false)
  RETURNING id INTO sid;
  INSERT INTO route_stops (route_id, stop_id, stop_order, travel_time_minutes, stop_delay_minutes, is_pickup_point, is_dropoff_point)
  VALUES (r_id, sid, i, ROUND((75.0/52)*i)::INT, 0, true, true);
  i := i + 1;
END LOOP;
RAISE NOTICE 'Ruta David → Caldera: % paradas', i;
END $$;
;
