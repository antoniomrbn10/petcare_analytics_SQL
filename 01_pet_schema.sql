-- ============================================================
-- 01_schema.sql — MascotasDB
-- Motor: MySQL
-- Descripción: Creación del modelo dimensional para análisis
--              de mascotas (perros y gatos), sus dueños,
--              servicios, salud y ubicación.
-- ============================================================
-- ============================================================
-- CREAMOS DATABASE
-- ============================================================
DROP DATABASE IF EXISTS MascotasDB;
CREATE DATABASE MascotasDB;
-- ============================================================
-- LIMPIEZA PREVIA: eliminamos tablas si ya existen
-- El orden importa: primero la tabla de hechos (que tiene FKs)
-- y luego las dimensiones.
-- ============================================================

DROP TABLE IF EXISTS fact_mascotas;
DROP TABLE IF EXISTS dim_estilo_vida;
DROP TABLE IF EXISTS dim_servicios;
DROP TABLE IF EXISTS dim_salud;
DROP TABLE IF EXISTS dim_ubicacion;
DROP TABLE IF EXISTS dim_dueños;

-- ============================================================
-- DIMENSIÓN 1: dim_duenos
-- Granularidad: 1 fila por dueño
-- Primary Key: dueño_id (INT AUTO_INCREMENT)
-- Justificación: tabla maestra de propietarios, referenciada
--   desde fact_mascotas. Email UNIQUE para evitar duplicados.
-- ============================================================

CREATE TABLE dim_dueños (
    dueño_id         INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100) NOT NULL,
    apellido        VARCHAR(100) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    edad            SMALLINT     NOT NULL CHECK (edad BETWEEN 18 AND 100),
    ocupacion       VARCHAR(100),
    horas_en_casa   SMALLINT     NOT NULL CHECK (horas_en_casa BETWEEN 0 AND 24),
    ingresos_anuales NUMERIC(10,2) CHECK (ingresos_anuales >= 0),
    tipo_vivienda   VARCHAR(50)  NOT NULL 
                    CHECK (tipo_vivienda IN ('piso', 'casa', 'chalet', 'apartamento')),
    tiene_jardin    BOOLEAN      NOT NULL DEFAULT FALSE,
    fecha_registro  DATE         NOT NULL DEFAULT (CURRENT_DATE) 
);

-- ============================================================
-- DIMENSIÓN 2: dim_ubicacion
-- Granularidad: 1 fila por ubicación única (ciudad + provincia)
-- PK: ubicacion_id (INT AUTO_INCREMENT)
-- Justificación: normaliza la información geográfica para
--   evitar redundancia en fact_mascotas y permitir análisis
--   por zona sin depender de texto libre.
-- ============================================================

CREATE TABLE dim_ubicacion (
    ubicacion_id    INT AUTO_INCREMENT PRIMARY KEY,
    ciudad          VARCHAR(100) NOT NULL,
    provincia       VARCHAR(100) NOT NULL,
    comunidad       VARCHAR(100) NOT NULL,
    tipo_zona       VARCHAR(20)  NOT NULL 
                    CHECK (tipo_zona IN ('urbana', 'suburbana', 'rural')),
    codigo_postal   CHAR(5)                        
);

-- ============================================================
-- DIMENSIÓN 3: dim_estilo_vida
-- Granularidad: 1 fila por perfil de estilo de vida de mascota
-- PK: estilo_id (INT AUTO_INCREMENT)
-- Justificación: desacopla los hábitos de la mascota del
--   registro principal, permitiendo reutilizar perfiles
--   similares y facilitar análisis de comportamiento.
-- ============================================================

CREATE TABLE dim_estilo_vida (
    estilo_id           INT AUTO_INCREMENT PRIMARY KEY, -- Cambiado SERIAL por INT AUTO_INCREMENT
    horas_paseo_dia     NUMERIC(3,1) NOT NULL DEFAULT 0
                        CHECK (horas_paseo_dia BETWEEN 0 AND 12),
    nivel_actividad     VARCHAR(20)  NOT NULL
                        CHECK (nivel_actividad IN ('sedentario', 'moderado', 'activo', 'muy_activo')),
    tipo_dieta          VARCHAR(50)  NOT NULL
                        CHECK (tipo_dieta IN ('pienso_seco', 'pienso_humedo', 'barf', 'mixta', 'casera')),
    convive_otros_animales BOOLEAN   NOT NULL DEFAULT FALSE,
    sale_exterior       BOOLEAN      NOT NULL DEFAULT TRUE,   -- relevante para gatos
    juguetes_al_mes     SMALLINT     DEFAULT 0 CHECK (juguetes_al_mes >= 0)
);

-- ============================================================
-- DIMENSIÓN 4: dim_servicios
-- Granularidad: 1 fila por perfil de servicios contratados
-- PK: servicio_id (INT AUTO_INCREMENT)
-- Justificación: agrupa los gastos recurrentes asociados a
--   una mascota. Permite calcular coste mensual/anual y
--   comparar perfiles de gasto entre razas o especies.
-- ============================================================

CREATE TABLE dim_servicios (
    servicio_id         INT AUTO_INCREMENT PRIMARY KEY,
    marca_pienso        VARCHAR(100),
    kg_pienso_mes       NUMERIC(5,2) CHECK (kg_pienso_mes >= 0),
    gasto_pienso_mes    NUMERIC(8,2) CHECK (gasto_pienso_mes >= 0),
    peluqueria_mes      NUMERIC(8,2) DEFAULT 0.0 CHECK (peluqueria_mes >= 0),
    guarderia_mes       NUMERIC(8,2) DEFAULT 0.0 CHECK (guarderia_mes >= 0),
    seguro_medico_mes   NUMERIC(8,2) DEFAULT 0.0 CHECK (seguro_medico_mes >= 0),
    accesorios_mes      NUMERIC(8,2) DEFAULT 0.0 CHECK (accesorios_mes >= 0),
    tiene_seguro        BOOLEAN      NOT NULL DEFAULT FALSE,
    frecuencia_peluqueria VARCHAR(20) 
                        CHECK (frecuencia_peluqueria IN ('semanal', 'mensual', 'trimestral', 'nunca'))
);

-- ============================================================
-- DIMENSIÓN 5: dim_salud
-- Granularidad: 1 fila por perfil de salud de mascota
-- PK: salud_id (INT AUTO_INCREMENT)
-- Justificación: separa el historial médico del registro
--   principal para facilitar análisis clínicos sin mezclar
--   datos demográficos con datos sanitarios.
-- ============================================================

CREATE TABLE dim_salud (
    salud_id            INT AUTO_INCREMENT PRIMARY KEY, 
    vacunas_al_dia      BOOLEAN      NOT NULL DEFAULT TRUE,
    castrado            BOOLEAN      NOT NULL DEFAULT FALSE,
    enfermedad_cronica  VARCHAR(200),                          -- NULL si no tiene
    visitas_vet_anio    SMALLINT     NOT NULL DEFAULT 1
                        CHECK (visitas_vet_anio >= 0),
    gasto_vet_anio      NUMERIC(8,2) DEFAULT 0 CHECK (gasto_vet_anio >= 0),
    medicacion_regular  BOOLEAN      NOT NULL DEFAULT FALSE,
    ultima_revision     DATE
);

-- ============================================================
-- TABLA DE HECHOS: fact_mascotas
-- Granularidad: 1 fila por mascota registrada
-- PK: mascota_id (INT AUTO_INCREMENT)
-- FKs: apuntan a todas las dimensiones (Declaradas al final)
-- Justificación: centraliza los atributos descriptivos de cada
--   mascota y conecta todas las dimensiones del modelo.
--   La fecha de adopción permite análisis temporales.
-- ============================================================

CREATE TABLE fact_mascotas (
    mascota_id      INT AUTO_INCREMENT PRIMARY KEY, -- Cambiado SERIAL por INT AUTO_INCREMENT
    nombre          VARCHAR(100) NOT NULL,
    especie         VARCHAR(10)  NOT NULL CHECK (especie IN ('perro', 'gato')),
    raza            VARCHAR(100) NOT NULL,
    sexo            CHAR(1)      NOT NULL CHECK (sexo IN ('M', 'H')),  -- M=macho, H=hembra
    edad_anios      SMALLINT     NOT NULL CHECK (edad_anios BETWEEN 0 AND 30),
    peso_kg         NUMERIC(5,2) NOT NULL CHECK (peso_kg > 0),
    color           VARCHAR(50),
    fecha_adopcion  DATE         NOT NULL,
    es_rescate      BOOLEAN      NOT NULL DEFAULT FALSE,

    -- 1. Declaramos las columnas que servirán de enlace
    dueño_id        INT NOT NULL,
    ubicacion_id    INT NOT NULL,
    estilo_id       INT NOT NULL,
    servicio_id     INT NOT NULL,
    salud_id        INT NOT NULL,

    -- 2. Creamos las relaciones explícitas
    FOREIGN KEY (dueño_id) REFERENCES dim_dueños(dueño_id) ON DELETE RESTRICT,
    FOREIGN KEY (ubicacion_id) REFERENCES dim_ubicacion(ubicacion_id) ON DELETE RESTRICT,
    FOREIGN KEY (estilo_id) REFERENCES dim_estilo_vida(estilo_id) ON DELETE RESTRICT,
    FOREIGN KEY (servicio_id) REFERENCES dim_servicios(servicio_id) ON DELETE RESTRICT,
    FOREIGN KEY (salud_id) REFERENCES dim_salud(salud_id) ON DELETE RESTRICT
);

-- ============================================================
-- ÍNDICES.
-- ============================================================
 
-- 1. Índice temporal (análisis de adopciones)
-- Justificación: Acelera los filtros por rangos de fechas y agrupaciones anuales del EDA.
ALTER TABLE fact_mascotas DROP INDEX idx_mascotas_fecha_adopcion;

CREATE INDEX idx_mascotas_fecha_adopcion 
ON fact_mascotas (fecha_adopcion)
COMMENT 'Mejora el rendimiento del análisis temporal de adopciones y antigüedad';

-- 2. Índice compuesto de segmentación (especie y raza)
-- Justificación: Optimiza las consultas que cruzan o filtran constantemente por tipo de animal.
ALTER TABLE fact_mascotas DROP INDEX idx_mascotas_especie_raza;

CREATE INDEX idx_mascotas_especie_raza 
ON fact_mascotas (especie, raza)
COMMENT 'Optimiza filtros y agrupaciones frecuentes por especie y raza en la tabla de hechos';

-- 3. Índice Demográfico (Edad de los dueños)
-- Justificación: Ideal para segmentar el comportamiento de gasto según la edad del propietario.
ALTER TABLE dim_duenos DROP INDEX idx_duenos_edad;
CREATE INDEX idx_dueños_edad 
ON dim_dueños (edad)
COMMENT 'Acelera el filtrado y segmentación por rangos de edad de los propietarios';

-- ============================================================
-- VISTAS DE NEGOCIO
-- ============================================================

-- Vista 1: resumen completo de cada mascota con sus dimensiones
-- Útil como capa semántica para consultas rápidas sin JOINs manuales
CREATE OR REPLACE VIEW v_resumen_mascotas AS
SELECT
    fm.mascota_id,
    fm.nombre                           AS mascota,
    fm.especie,
    fm.raza,
    fm.sexo,
    fm.edad_anios,
    fm.peso_kg,
    fm.fecha_adopcion,
    fm.es_rescate,
    CONCAT(dd.nombre, ' ', dd.apellido) AS dueño,      -- Cambiado || por CONCAT() manteniendo la ñ
    dd.edad                             AS edad_dueño, -- Manteniendo la ñ
    dd.tipo_vivienda,
    dd.tiene_jardin,
    dd.horas_en_casa,
    dd.ingresos_anuales,
    du.ciudad,
    du.provincia,
    du.tipo_zona,
    dev.horas_paseo_dia,
    dev.nivel_actividad,
    dev.tipo_dieta,
    dev.convive_otros_animales,
    ds.marca_pienso,
    ds.gasto_pienso_mes,
    ds.peluqueria_mes,
    ds.guarderia_mes,
    ds.seguro_medico_mes,
    ds.accesorios_mes,
    ds.tiene_seguro,
    dsa.vacunas_al_dia,
    dsa.castrado,
    dsa.visitas_vet_anio,
    dsa.gasto_vet_anio,
    dsa.medicacion_regular,
    dsa.enfermedad_cronica
FROM fact_mascotas fm
-- Joins manteniendo tus eñes originales en las tablas y llaves
JOIN dim_dueños     dd  ON fm.dueño_id     = dd.dueño_id 
JOIN dim_ubicacion  du  ON fm.ubicacion_id = du.ubicacion_id
JOIN dim_estilo_vida dev ON fm.estilo_id    = dev.estilo_id
JOIN dim_servicios   ds  ON fm.servicio_id  = ds.servicio_id
JOIN dim_salud       dsa ON fm.salud_id     = dsa.salud_id;

 
-- Vista 2: gasto mensual total por dueño
-- Suma todos los gastos recurrentes para ranking de inversión en mascotas
CREATE OR REPLACE VIEW v_gasto_por_dueño AS
SELECT
    dd.dueño_id,
    CONCAT(dd.nombre, ' ', dd.apellido)                         AS dueño,
    COUNT(fm.mascota_id)                                        AS num_mascotas,
    ROUND(SUM(
        IFNULL(ds.gasto_pienso_mes, 0) +   -- Si es NULL, se convierte en 0
        IFNULL(ds.peluqueria_mes, 0)   +   -- Si es NULL, se convierte en 0
        IFNULL(ds.guarderia_mes, 0)    +   -- ... y así con todos
        IFNULL(ds.seguro_medico_mes, 0)+
        IFNULL(ds.accesorios_mes, 0)
    ), 2)                                                       AS gasto_mensual_total,
    ROUND(SUM(IFNULL(dsa.gasto_vet_anio, 0)) / 12, 2)         AS gasto_vet_mensual_equiv,
    dd.ingresos_anuales
FROM dim_dueños dd
JOIN fact_mascotas fm  ON dd.dueño_id    = fm.dueño_id
JOIN dim_servicios ds  ON fm.servicio_id = ds.servicio_id
JOIN dim_salud dsa     ON fm.salud_id    = dsa.salud_id
GROUP BY dd.dueño_id, dd.nombre, dd.apellido, dd.ingresos_anuales;

-- ============================================================
-- FUNCIÓN: fn_gasto_total_mascota
-- Devuelve el gasto mensual total de una mascota dado su ID
-- ============================================================

-- 1. Eliminamos la función si ya existía para poder "reemplazarla"
DROP FUNCTION IF EXISTS fn_gasto_total_mascota;

-- 2. Cambiamos el delimitador a // para que MySQL sepa dónde termina realmente la función
DELIMITER //

CREATE FUNCTION fn_gasto_total_mascota(p_mascota_id INT)
RETURNS DECIMAL(10,2) -- Especificamos el tipo de retorno con 2 decimales
DETERMINISTIC        -- Indica que con el mismo ID siempre dará el mismo resultado
COMMENT 'Devuelve el gasto mensual total (servicios + veterinario prorrateado) para una mascota'
BEGIN
    
    DECLARE v_gasto DECIMAL(10,2);

    SELECT
        IFNULL(ds.gasto_pienso_mes, 0) +
        IFNULL(ds.peluqueria_mes, 0)   +
        IFNULL(ds.guarderia_mes, 0)    +
        IFNULL(ds.seguro_medico_mes, 0)+
        IFNULL(ds.accesorios_mes, 0)   +
        (IFNULL(dsa.gasto_vet_anio, 0) / 12)
    INTO v_gasto -- Guardamos el resultado en nuestra variable
    FROM fact_mascotas fm
    JOIN dim_servicios ds ON fm.servicio_id = ds.servicio_id
    JOIN dim_salud     dsa ON fm.salud_id    = dsa.salud_id
    WHERE fm.mascota_id = p_mascota_id;

    -- Devolvemos el valor redondeado a 2 decimales
    RETURN ROUND(v_gasto, 2);
END //

-- 3. Devolvemos el delimitador al punto y coma normal de SQL
DELIMITER ;

-- 4. Calcular el gasto total de la mascota con el ID número 5 (por ejemplo)
SELECT fn_gasto_total_mascota(6) AS gasto_de_esta_mascota;
