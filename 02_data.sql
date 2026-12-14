-- ============================================================
-- 02_data.sql — MascotasDB
-- Motor: MySQL
-- Descripción: Carga de datos de prueba con INSERT y
--              operaciones de limpieza con transacciones.
--              Incluye datos con errores intencionales para
--              demostrar validación y corrección en 03_eda.sql
-- ============================================================


-- ============================================================
-- CARGA DE dim_dueños (20 dueños)
-- ============================================================

BEGIN;

INSERT INTO dim_dueños (nombre, apellido, email, edad, ocupacion, horas_en_casa, ingresos_anuales, tipo_vivienda, tiene_jardin)
VALUES
    ('Laura',    'García',     'laura.garcia@email.com',     34, 'Veterinaria',          8,  38000,  'piso',       FALSE),
    ('Carlos',   'Martínez',   'carlos.martinez@email.com',  45, 'Ingeniero',             5,  55000,  'chalet',     TRUE),
    ('Ana',      'López',      'ana.lopez@email.com',        28, 'Diseñadora',           10,  27000,  'apartamento',FALSE),
    ('Miguel',   'Sánchez',    'miguel.sanchez@email.com',   52, 'Médico',                6,  72000,  'casa',       TRUE),
    ('Sofía',    'Fernández',  'sofia.fernandez@email.com',  31, 'Profesora',             9,  31000,  'piso',       FALSE),
    ('Javier',   'Ruiz',       'javier.ruiz@email.com',      41, 'Autónomo',             12,  42000,  'casa',       TRUE),
    ('Marta',    'Torres',     'marta.torres@email.com',     25, 'Estudiante',           14,  12000,  'piso',       FALSE),
    ('Pablo',    'Díaz',       'pablo.diaz@email.com',       38, 'Comercial',             7,  46000,  'chalet',     TRUE),
    ('Elena',    'Moreno',     'elena.moreno@email.com',     29, 'Enfermera',             8,  29000,  'apartamento',FALSE),
    ('David',    'Álvarez',    'david.alvarez@email.com',    55, 'Abogado',               4,  80000,  'chalet',     TRUE),
    ('Lucía',    'Romero',     'lucia.romero@email.com',     33, 'Arquitecta',            6,  48000,  'piso',       FALSE),
    ('Andrés',   'Herrera',    'andres.herrera@email.com',   47, 'Contable',              7,  39000,  'casa',       TRUE),
    ('Patricia', 'Jiménez',    'patricia.jimenez@email.com', 36, 'Farmacéutica',          9,  44000,  'piso',       FALSE),
    ('Roberto',  'Gil',        'roberto.gil@email.com',      50, 'Director RRHH',         5,  65000,  'chalet',     TRUE),
    ('Carmen',   'Vega',       'carmen.vega@email.com',      27, 'Periodista',           11,  24000,  'apartamento',FALSE),
    ('Fernando', 'Castro',     'fernando.castro@email.com',  43, 'Fontanero',             8,  35000,  'casa',       TRUE),
    ('Isabel',   'Ortega',     'isabel.ortega@email.com',    39, 'Psicóloga',            10,  40000,  'piso',       FALSE),
    ('Raúl',     'Molina',     'raul.molina@email.com',      31, 'Programador',          13,  52000,  'piso',       FALSE),
    ('Beatriz',  'Delgado',    'beatriz.delgado@email.com',  44, 'Nutricionista',         9,  36000,  'casa',       TRUE),
    ('Álvaro',   'Navarro',    'alvaro.navarro@email.com',   26, 'Camarero',             10,  18000,  'apartamento',FALSE);

COMMIT;


-- ============================================================
-- CARGA DE dim_ubicacion (10 ubicaciones)
-- ============================================================

BEGIN;

INSERT INTO dim_ubicacion (ciudad, provincia, comunidad, tipo_zona, codigo_postal)
VALUES
    ('Madrid',        'Madrid',        'Comunidad de Madrid',    'urbana',    '28001'),
    ('Barcelona',     'Barcelona',     'Cataluña',               'urbana',    '08001'),
    ('Sevilla',       'Sevilla',       'Andalucía',              'urbana',    '41001'),
    ('Valencia',      'Valencia',      'Comunidad Valenciana',   'urbana',    '46001'),
    ('Zaragoza',      'Zaragoza',      'Aragón',                 'urbana',    '50001'),
    ('Pozuelo',       'Madrid',        'Comunidad de Madrid',    'suburbana', '28223'),
    ('Getafe',        'Madrid',        'Comunidad de Madrid',    'suburbana', '28901'),
    ('El Prat',       'Barcelona',     'Cataluña',               'suburbana', '08820'),
    ('Ronda',         'Málaga',        'Andalucía',              'rural',     '29400'),
    ('Buñol',         'Valencia',      'Comunidad Valenciana',   'rural',     '46360');

COMMIT;


-- ============================================================
-- CARGA DE dim_estilo_vida (15 perfiles)
-- ============================================================

BEGIN;

INSERT INTO dim_estilo_vida (horas_paseo_dia, nivel_actividad, tipo_dieta, convive_otros_animales, sale_exterior, juguetes_al_mes)
VALUES
    (2.0, 'moderado',   'pienso_seco',    FALSE, TRUE,  2),
    (3.5, 'activo',     'pienso_seco',    FALSE, TRUE,  3),
    (0.5, 'sedentario', 'pienso_humedo',  TRUE,  FALSE, 1),
    (4.0, 'muy_activo', 'barf',           FALSE, TRUE,  4),
    (1.0, 'sedentario', 'mixta',          TRUE,  FALSE, 2),
    (2.5, 'moderado',   'pienso_seco',    TRUE,  TRUE,  2),
    (0.0, 'sedentario', 'pienso_humedo',  FALSE, FALSE, 1),
    (5.0, 'muy_activo', 'barf',           FALSE, TRUE,  5),
    (1.5, 'moderado',   'casera',         TRUE,  TRUE,  3),
    (3.0, 'activo',     'mixta',          FALSE, TRUE,  2),
    (0.0, 'sedentario', 'pienso_seco',    TRUE,  FALSE, 1),
    (2.0, 'moderado',   'pienso_humedo',  FALSE, TRUE,  2),
    (4.5, 'muy_activo', 'barf',           TRUE,  TRUE,  4),
    (1.0, 'sedentario', 'pienso_seco',    FALSE, FALSE, 1),
    (3.0, 'activo',     'pienso_seco',    TRUE,  TRUE,  3);

COMMIT;


-- ============================================================
-- CARGA DE dim_servicios (20 perfiles de gasto)
-- ============================================================

BEGIN;

INSERT INTO dim_servicios (marca_pienso, kg_pienso_mes, gasto_pienso_mes, peluqueria_mes, guarderia_mes, seguro_medico_mes, accesorios_mes, tiene_seguro, frecuencia_peluqueria)
VALUES
    ('Royal Canin',   4.0,  45.00,  20.00,   0.00,  15.00, 10.00, TRUE,  'mensual'),
    ('Hill''s',       6.0,  60.00,  35.00,   0.00,  20.00, 15.00, TRUE,  'mensual'),
    ('Purina Pro',    3.0,  30.00,   0.00,   0.00,   0.00,  5.00, FALSE, 'nunca'),
    ('Orijen',        5.0,  80.00,  50.00, 200.00,  25.00, 20.00, TRUE,  'mensual'),
    ('Whiskas',       2.0,  18.00,   0.00,   0.00,   0.00,  8.00, FALSE, 'nunca'),
    ('Royal Canin',   4.5,  50.00,  15.00,   0.00,  15.00, 10.00, TRUE,  'mensual'),
    ('Eukanuba',      7.0,  70.00,  30.00, 150.00,  20.00, 12.00, TRUE,  'mensual'),
    ('Advance',       3.5,  38.00,   0.00,   0.00,  10.00,  6.00, TRUE,  'nunca'),
    ('Acana',         5.5,  75.00,  45.00,   0.00,  22.00, 18.00, TRUE,  'trimestral'),
    ('Purina Pro',    4.0,  42.00,  25.00,   0.00,  15.00, 10.00, TRUE,  'mensual'),
    ('Felix',         1.5,  15.00,   0.00,   0.00,   0.00,  5.00, FALSE, 'nunca'),
    ('Hill''s',       5.0,  55.00,  40.00,   0.00,  18.00, 12.00, TRUE,  'mensual'),
    ('Bozita',        3.0,  28.00,   0.00,   0.00,   8.00,  7.00, TRUE,  'nunca'),
    ('Taste Wild',    6.0,  72.00,  35.00, 180.00,  25.00, 15.00, TRUE,  'mensual'),
    ('Whiskas',       2.5,  20.00,   0.00,   0.00,   0.00,  6.00, FALSE, 'nunca'),
    ('Royal Canin',   8.0,  90.00,  60.00,   0.00,  30.00, 25.00, TRUE,  'mensual'),
    ('Orijen',        4.0,  82.00,  55.00, 220.00,  28.00, 22.00, TRUE,  'mensual'),
    ('Advance',       3.0,  32.00,  10.00,   0.00,  10.00,  8.00, TRUE,  'trimestral'),
    ('Purina Pro',    5.0,  48.00,  20.00,   0.00,  15.00, 10.00, TRUE,  'mensual'),
    ('Eukanuba',      4.5,  55.00,  30.00, 100.00,  20.00, 14.00, TRUE,  'mensual');

COMMIT;


-- ============================================================
-- CARGA DE dim_salud (20 perfiles de salud)
-- ============================================================

BEGIN;

INSERT INTO dim_salud (vacunas_al_dia, castrado, enfermedad_cronica, visitas_vet_anio, gasto_vet_anio, medicacion_regular, ultima_revision)
VALUES
    (TRUE,  TRUE,  NULL,                    2,   150.00, FALSE, '2024-11-15'),
    (TRUE,  TRUE,  NULL,                    3,   200.00, FALSE, '2025-01-20'),
    (FALSE, FALSE, 'diabetes felina',       6,   800.00, TRUE,  '2025-02-10'),
    (TRUE,  TRUE,  NULL,                    1,   100.00, FALSE, '2024-09-05'),
    (TRUE,  FALSE, NULL,                    2,   180.00, FALSE, '2025-03-01'),
    (TRUE,  TRUE,  'displasia de cadera',   4,   500.00, TRUE,  '2025-01-08'),
    (FALSE, FALSE, NULL,                    1,    80.00, FALSE, '2024-07-22'),
    (TRUE,  TRUE,  NULL,                    2,   160.00, FALSE, '2025-02-14'),
    (TRUE,  TRUE,  'epilepsia',             5,   650.00, TRUE,  '2025-03-10'),
    (TRUE,  FALSE, NULL,                    2,   140.00, FALSE, '2025-01-30'),
    (TRUE,  TRUE,  NULL,                    1,    90.00, FALSE, '2024-12-01'),
    (FALSE, FALSE, 'alergia alimentaria',   4,   350.00, TRUE,  '2025-02-25'),
    (TRUE,  TRUE,  NULL,                    3,   220.00, FALSE, '2025-01-15'),
    (TRUE,  TRUE,  NULL,                    2,   175.00, FALSE, '2024-10-20'),
    (TRUE,  FALSE, 'hipertiroidismo',       6,   720.00, TRUE,  '2025-03-05'),
    (TRUE,  TRUE,  NULL,                    1,   120.00, FALSE, '2024-08-18'),
    (TRUE,  TRUE,  NULL,                    2,   145.00, FALSE, '2025-02-01'),
    (FALSE, FALSE, 'leishmaniosis',         8,  1200.00, TRUE,  '2025-03-15'),
    (TRUE,  TRUE,  NULL,                    2,   165.00, FALSE, '2025-01-05'),
    (TRUE,  TRUE,  NULL,                    3,   210.00, FALSE, '2025-02-20');

COMMIT;

-- ============================================================
-- CARGA DE fact_mascotas (25 mascotas)
-- Incluimos algunos registros con "errores" intencionales
-- que se detectarán y corregirán en 03_eda.sql:
--   - peso_kg con valor sospechosamente alto (outlier)
--   - edad_anios = 0 (recién nacido, posible error)
-- ============================================================
 
BEGIN;
 
INSERT INTO fact_mascotas (nombre, especie, raza, sexo, edad_anios, peso_kg, color, fecha_adopcion, es_rescate, dueño_id, ubicacion_id, estilo_id, servicio_id, salud_id)
VALUES
    ('Rocky',    'perro', 'Labrador Retriever',  'M',  5,  32.5, 'amarillo',  '2020-03-15', FALSE, 1,  1,  2,  1,  1),
    ('Luna',     'gato',  'Persa',               'H',  3,   4.2, 'blanco',    '2022-06-01', TRUE,  2,  2,  3,  5,  2),
    ('Max',      'perro', 'Pastor Alemán',        'M',  7,  35.0, 'negro/marrón','2018-09-10',FALSE, 3,  1,  4,  7,  3),
    ('Mia',      'gato',  'Siamés',              'H',  2,   3.8, 'crema',     '2023-01-20', TRUE,  4,  3,  7, 11,  4),
    ('Toby',     'perro', 'Golden Retriever',     'M',  4,  30.0, 'dorado',    '2021-05-08', FALSE, 5,  4,  6,  2,  5),
    ('Nala',     'gato',  'Maine Coon',           'H',  6,   6.5, 'gris',      '2019-11-25', FALSE, 6,  5,  5,  3,  6),
    ('Bruno',    'perro', 'Bulldog Francés',      'M',  3,  12.0, 'atigrado',  '2022-02-14', TRUE,  7,  6,  1,  8, 11),
    ('Cleo',     'gato',  'Europeo Común',        'H',  8,   4.0, 'naranja',   '2017-07-30', FALSE, 8,  2, 11,  5,  7),
    ('Ares',     'perro', 'Rottweiler',           'M',  6,  48.0, 'negro/fuego','2019-04-12',FALSE, 9,  7,  4, 14,  8),
    ('Kira',     'perra', 'Husky Siberiano',      'H',  4,  22.0, 'blanco/gris','2021-08-19',TRUE,  10, 8,  8, 10,  9),
    -- NOTA: "perra" no pasará el CHECK (especie), se corrige abajo
    ('Simba',    'gato',  'Bengalí',              'M',  1,   4.5, 'manchado',  '2024-03-01', FALSE, 11, 1, 14,  5, 10),
    ('Lola',     'perro', 'Caniche',              'H',  9,   5.5, 'blanco',    '2016-10-05', FALSE, 12, 9, 12,  6, 11),
    ('Thor',     'perro', 'Dóberman',             'M',  2,  36.0, 'negro/caoba','2023-05-22',FALSE, 13, 3, 13,  2, 12),
    ('Mochi',    'gato',  'Scottish Fold',        'H',  4,   4.1, 'gris',      '2021-09-18', TRUE,  14, 4,  7, 13, 13),
    ('Duke',     'perro', 'Boxer',                'M',  5,  28.0, 'leonado',   '2020-12-01', FALSE, 15, 5,  2,  4, 14),
    ('Nube',     'gato',  'Ragdoll',              'H',  7,   6.8, 'blanco',    '2018-06-15', FALSE, 16, 6, 11,  3, 15),
    ('Bolt',     'perro', 'Dálmata',              'M',  3,  24.0, 'blanco/negro','2022-11-30',TRUE, 17, 7, 15,  9, 16),
    ('Mimi',     'gato',  'Angora',               'H',  5,   3.5, 'blanco',    '2020-04-10', FALSE, 18, 1,  7, 11, 17),
    ('Rex',      'perro', 'Pastor Belga',         'M', 11,  29.0, 'negro',     '2014-02-20', FALSE, 19, 8, 10, 19, 18),
    ('Pipa',     'gato',  'Abisinio',             'H',  2,   3.9, 'leonado',   '2023-07-14', TRUE,  20, 2,  3, 15, 19),
    ('Zeus',     'perro', 'Gran Danés',           'M',  4,  70.0, 'gris',      '2021-01-11', FALSE, 1,  1,  8, 16, 20),  -- outlier peso
    ('Katy',     'gato',  'Persa',                'H',  3,   4.3, 'blanco',    '2022-08-25', FALSE, 2,  2,  5, 12,  1),
    ('Buddy',    'perro', 'Beagle',               'M',  6,  12.5, 'tricolor',  '2019-03-17', FALSE, 3,  3,  1,  6,  2),
    ('Isis',     'gato',  'Siamés',               'H',  0,   0.8, 'crema',     '2025-03-01', FALSE, 4,  4,  7, 11,  4),  -- edad 0, posible cachorro
    ('Lobo',     'perro', 'Malamute de Alaska',   'M',  8,  40.0, 'gris/blanco','2017-05-09',FALSE, 5, 10,  4, 17,  5);
 
COMMIT;
 
-- Nota: el registro de Kira con especie='perra' fallará el CHECK constraint.
-- Para corregirlo, lo insertamos correctamente:
 
BEGIN;
INSERT INTO fact_mascotas (nombre, especie, raza, sexo, edad_anios, peso_kg, color, fecha_adopcion, es_rescate, dueño_id, ubicacion_id, estilo_id, servicio_id, salud_id)
VALUES ('Kira', 'perro', 'Husky Siberiano', 'H', 4, 22.0, 'blanco/gris', '2021-08-19', TRUE, 10, 8, 8, 10, 9);
COMMIT;
 
-- Insertamos de nuevo el resto
 INSERT INTO fact_mascotas (nombre, especie, raza, sexo, edad_anios, peso_kg, color, fecha_adopcion, es_rescate, dueño_id, ubicacion_id, estilo_id, servicio_id, salud_id)
VALUES
    ('Rocky',    'perro', 'Labrador Retriever',  'M',  5,  32.5, 'amarillo',  '2020-03-15', FALSE, 1,  1,  2,  1,  1),
    ('Luna',     'gato',  'Persa',               'H',  3,   4.2, 'blanco',    '2022-06-01', TRUE,  2,  2,  3,  5,  2),
    ('Max',      'perro', 'Pastor Alemán',        'M',  7,  35.0, 'negro/marrón','2018-09-10',FALSE, 3,  1,  4,  7,  3),
    ('Mia',      'gato',  'Siamés',              'H',  2,   3.8, 'crema',     '2023-01-20', TRUE,  4,  3,  7, 11,  4),
    ('Toby',     'perro', 'Golden Retriever',     'M',  4,  30.0, 'dorado',    '2021-05-08', FALSE, 5,  4,  6,  2,  5),
    ('Nala',     'gato',  'Maine Coon',           'H',  6,   6.5, 'gris',      '2019-11-25', FALSE, 6,  5,  5,  3,  6),
    ('Bruno',    'perro', 'Bulldog Francés',      'M',  3,  12.0, 'atigrado',  '2022-02-14', TRUE,  7,  6,  1,  8, 11),
    ('Cleo',     'gato',  'Europeo Común',        'H',  8,   4.0, 'naranja',   '2017-07-30', FALSE, 8,  2, 11,  5,  7),
    ('Ares',     'perro', 'Rottweiler',           'M',  6,  48.0, 'negro/fuego','2019-04-12',FALSE, 9,  7,  4, 14,  8),
    ('Simba',    'gato',  'Bengalí',              'M',  1,   4.5, 'manchado',  '2024-03-01', FALSE, 11, 1, 14,  5, 10),
    ('Lola',     'perro', 'Caniche',              'H',  9,   5.5, 'blanco',    '2016-10-05', FALSE, 12, 9, 12,  6, 11),
    ('Thor',     'perro', 'Dóberman',             'M',  2,  36.0, 'negro/caoba','2023-05-22',FALSE, 13, 3, 13,  2, 12),
    ('Mochi',    'gato',  'Scottish Fold',        'H',  4,   4.1, 'gris',      '2021-09-18', TRUE,  14, 4,  7, 13, 13),
    ('Duke',     'perro', 'Boxer',                'M',  5,  28.0, 'leonado',   '2020-12-01', FALSE, 15, 5,  2,  4, 14),
    ('Nube',     'gato',  'Ragdoll',              'H',  7,   6.8, 'blanco',    '2018-06-15', FALSE, 16, 6, 11,  3, 15),
    ('Bolt',     'perro', 'Dálmata',              'M',  3,  24.0, 'blanco/negro','2022-11-30',TRUE, 17, 7, 15,  9, 16),
    ('Mimi',     'gato',  'Angora',               'H',  5,   3.5, 'blanco',    '2020-04-10', FALSE, 18, 1,  7, 11, 17),
    ('Rex',      'perro', 'Pastor Belga',         'M', 11,  29.0, 'negro',     '2014-02-20', FALSE, 19, 8, 10, 19, 18),
    ('Pipa',     'gato',  'Abisinio',             'H',  2,   3.9, 'leonado',   '2023-07-14', TRUE,  20, 2,  3, 15, 19),
    ('Zeus',     'perro', 'Gran Danés',           'M',  4,  70.0, 'gris',      '2021-01-11', FALSE, 1,  1,  8, 16, 20),  -- outlier peso
    ('Katy',     'gato',  'Persa',                'H',  3,   4.3, 'blanco',    '2022-08-25', FALSE, 2,  2,  5, 12,  1),
    ('Buddy',    'perro', 'Beagle',               'M',  6,  12.5, 'tricolor',  '2019-03-17', FALSE, 3,  3,  1,  6,  2),
    ('Isis',     'gato',  'Siamés',               'H',  0,   0.8, 'crema',     '2025-03-01', FALSE, 4,  4,  7, 11,  4),  -- edad 0, posible cachorro
    ('Lobo',     'perro', 'Malamute de Alaska',   'M',  8,  40.0, 'gris/blanco','2017-05-09',FALSE, 5, 10,  4, 17,  5);
 
COMMIT;

-- ============================================================
-- DEMOSTRACIÓN DE UPDATE Y DELETE
-- ============================================================
 
-- UPDATE: corrección de un peso incorrecto detectado en QA
-- Zeus (Gran Danés) con 70kg es posible pero está en el límite;
-- actualizamos su peso tras verificación veterinaria
UPDATE fact_mascotas
SET peso_kg = 65.0
WHERE nombre = 'Zeus' AND raza = 'Gran Danés';
 
-- UPDATE: un dueño cambia de tipo de vivienda
UPDATE dim_dueños
SET tipo_vivienda = 'casa',
    tiene_jardin  = TRUE
WHERE email = 'marta.torres@email.com';
 
-- DELETE: eliminamos un registro de prueba duplicado (si existiera)
-- Ejemplo seguro con subquery para no borrar datos reales
-- Limpieza de duplicados manteniendo solo la mascota con el ID más reciente
DELETE f1 
FROM fact_mascotas f1
INNER JOIN fact_mascotas f2 
    ON f1.nombre = f2.nombre 
   AND f1.dueño_id = f2.dueño_id 
WHERE f1.mascota_id < f2.mascota_id;
