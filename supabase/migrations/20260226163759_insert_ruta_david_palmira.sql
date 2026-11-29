
DO $$
DECLARE r_id UUID; stop_data RECORD; i INT := 0; sid UUID;
BEGIN
INSERT INTO routes (name, description, origin_city, destination_city, distance_km, estimated_duration_minutes, color, direction, status)
VALUES ('David → Palmira', 'Ruta de transporte público de David a Palmira', 'David', 'Palmira', 72, 100, '#00897B', 'inbound', 'ACTIVE')
RETURNING id INTO r_id;

FOR stop_data IN SELECT name, lat, lng, city, stype FROM (VALUES
    ('P. Plaza San Francisco (D>P)', 8.7382538, -82.4330994, 'Boquete', 'REGULAR'),
    ('P. Escuela Alto Boquete (D>P)',8.7321499, -82.4336354, 'Boquete', 'REGULAR'),
    ('P. 10 (D>P)',                  8.7293230, -82.4340776, 'Boquete', 'REGULAR'),
    ('P. 11 (D>P)',                  8.7275817, -82.4348154, 'Boquete', 'REGULAR'),
    ('P. MercaMax (D>P)',            8.7255787, -82.4359451, 'Boquete', 'REGULAR'),
    ('P. Seminario (D>P)',           8.7218976, -82.4379503, 'Boquete', 'REGULAR'),
    ('P. Instituto Guadalupano (D>P)',8.7197081,-82.4391483, 'Boquete', 'REGULAR'),
    ('P. UNACHI Boquete (D>P)',      8.7165669, -82.4408624, 'Boquete', 'REGULAR'),
    ('P.16 (D>P)',                   8.7139392, -82.4423294, 'Boquete', 'REGULAR'),
    ('P. 17 (D>P)',                  8.7122196, -82.4433471, 'Boquete', 'REGULAR'),
    ('P. Hogar Trisker (D>P)',       8.6969771, -82.4484517, 'Boquete', 'REGULAR'),
    ('P. 20 (D>P)',                  8.6874249, -82.4510803, 'Boquete', 'REGULAR'),
    ('P. Entrada de Caldera (D>P)',  8.6678999, -82.4462348, 'Dolega',  'REGULAR'),
    ('P. Los Molinos (D>P)',         8.6588979, -82.4417667, 'Dolega',  'REGULAR'),
    ('P. Isabella Gardens (D>P)',    8.6577004, -82.4411605, 'Dolega',  'REGULAR'),
    ('P.24 (D>P)',                   8.6472681, -82.4363596, 'Dolega',  'REGULAR'),
    ('P. Johny Woodland (D>P)',      8.6433880, -82.4345935, 'Dolega',  'REGULAR'),
    ('P. AIB (D>P)',                 8.6278080, -82.4274531, 'Dolega',  'REGULAR'),
    ('P.27 (D>P)',                   8.6234797, -82.4254989, 'Dolega',  'REGULAR'),
    ('P. Pomarrosa (D>P)',           8.6202619, -82.4239767, 'Dolega',  'REGULAR'),
    ('P.29 (D>P)',                   8.6169195, -82.4229218, 'Dolega',  'REGULAR'),
    ('P.30 (D>P)',                   8.6144011, -82.4228017, 'Dolega',  'REGULAR'),
    ('P. 31 (D>P)',                  8.6102530, -82.4225976, 'Dolega',  'REGULAR'),
    ('P. 32 (D>P)',                  8.6006107, -82.4211566, 'Dolega',  'REGULAR'),
    ('P. 33 (D>P)',                  8.5983885, -82.4200162, 'Dolega',  'REGULAR'),
    ('P. 34 (D>P)',                  8.5914154, -82.4213832, 'Dolega',  'REGULAR'),
    ('P. La Torre',                  8.5842058, -82.4229429, 'Dolega',  'REGULAR'),
    ('P. Fresas Gourmet',            8.5785467, -82.4231551, 'Dolega',  'REGULAR'),
    ('P. El Caño (D>P)',             8.5746042, -82.4212994, 'Dolega',  'REGULAR'),
    ('P. Dolega (D>P)',              8.5658030, -82.4162278, 'Dolega',  'TERMINAL'),
    ('P. El Flor (D>P)',             8.5516692, -82.4189188, 'Dolega',  'REGULAR'),
    ('P. Complejo (D>P)',            8.5040506, -82.4246805, 'David',   'REGULAR'),
    ('P. 48 (D>P)',                  8.4978514, -82.4254706, 'David',   'REGULAR'),
    ('P. El Cruce (D>P)',            8.4948946, -82.4254776, 'David',   'REGULAR'),
    ('P. Vella Vista (D>P)',         8.4919557, -82.4251941, 'David',   'REGULAR'),
    ('P. Portachuelo (D>P)',         8.4759182, -82.4202329, 'David',   'REGULAR'),
    ('P. Portachuelo Vieja (D>P)',   8.4754650, -82.4204772, 'David',   'REGULAR'),
    ('P. CONSA (D>P)',               8.4552106, -82.4207317, 'David',   'REGULAR'),
    ('P. Jorón (D>P)',               8.4521084, -82.4211461, 'David',   'REGULAR'),
    ('P. Santa Cruz (D>P)',          8.4503250, -82.4213788, 'David',   'REGULAR'),
    ('P. Terronal (D>P)',            8.4462536, -82.4213439, 'David',   'REGULAR'),
    ('P. Super Barú Interamericana (D>P)', 8.4445818, -82.4221416, 'David', 'REGULAR'),
    ('P.58 (D>P)',                   8.4426552, -82.4218100, 'David',   'REGULAR'),
    ('P. 59 (D>P)',                  8.4388768, -82.4220722, 'David',   'REGULAR'),
    ('P.60 (D>P)',                   8.4357775, -82.4210319, 'David',   'REGULAR'),
    ('Terminal de Buses David (D>P)',8.4334255, -82.4231136, 'David',   'TERMINAL'),
    ('P. Premiun Center',            8.5080045, -82.4242084, 'David',   'REGULAR'),
    ('P. Balmoral',                  8.5097514, -82.4239683, 'David',   'REGULAR'),
    ('P. Algarrobos',                8.5116647, -82.4237289, 'David',   'REGULAR'),
    ('P. Forastero',                 8.5205980, -82.4225716, 'David',   'REGULAR'),
    ('P. Ave Gustavino',             8.5259111, -82.4219091, 'David',   'REGULAR'),
    ('P. Ent. Rincón (D>P)',         8.5322854, -82.4210570, 'David',   'REGULAR'),
    ('P. 66 (D>P)',                  8.5344038, -82.4207780, 'David',   'REGULAR'),
    ('P. El Pinar (D>P-2)',          8.5472523, -82.4190910, 'Dolega',  'REGULAR'),
    ('P. El Flor (D>P-2)',           8.5511350, -82.4185404, 'Dolega',  'REGULAR'),
    ('P. 69',                        8.5584545, -82.4151901, 'Dolega',  'REGULAR'),
    ('P. Beneficio Berlina (D>P)',   8.7443598, -82.4449356, 'Palmira', 'REGULAR'),
    ('P. Palmira Centro (D>P)',      8.7426476, -82.4511742, 'Palmira', 'TERMINAL'),
    ('P. Junta Comunal Palmira (D>P)',8.7420258,-82.4524654, 'Palmira', 'REGULAR'),
    ('P. Mi Jardín (D>P)',           8.7412388, -82.4532098, 'Palmira', 'REGULAR'),
    ('P. Finca Orquídeas (D>P)',     8.7377517, -82.4541146, 'Palmira', 'REGULAR'),
    ('P. Hacienda La Esmeralda (D>P)',8.7353738,-82.4593808, 'Palmira', 'REGULAR'),
    ('P. Esc. Palmira Abajo (D>P)',  8.7280440, -82.4663244, 'Palmira', 'REGULAR')
  ) AS t(name, lat, lng, city, stype)
LOOP
  INSERT INTO bus_stops (name, latitude, longitude, city, stop_type, has_shelter, has_seating, is_accessible)
  VALUES (stop_data.name, stop_data.lat, stop_data.lng, stop_data.city, stop_data.stype::stoptype, false, false, false)
  RETURNING id INTO sid;
  INSERT INTO route_stops (route_id, stop_id, stop_order, travel_time_minutes, stop_delay_minutes, is_pickup_point, is_dropoff_point)
  VALUES (r_id, sid, i, ROUND((100.0/60)*i)::INT, 0, true, true);
  i := i + 1;
END LOOP;
RAISE NOTICE 'Ruta David → Palmira: % paradas', i;
END $$;
;
