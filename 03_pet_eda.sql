-- ============================================================
-- 03_eda.sql — MascotasDB;
-- Motor: MySQL
-- Descripción: Análisis exploratorio completo. Incluye:
--   1. Validación y limpieza de datos
--   2. EDA descriptivo
--   3. Consultas analíticas de negocio con insights
-- ============================================================

SELECT 
    *
FROM
    dim_dueños;

SELECT 
    *
FROM
    dim_ubicacion;
    
SELECT 
    *
FROM
    dim_estilo_vida;

SELECT 
    *
FROM
    dim_salud;

SELECT 
    *
FROM
    dim_servicios;

SELECT 
    *
FROM
    fact_mascotas;

-- ============================================================
-- BLOQUE 1: CALIDAD DE DATOS
-- Detectamos y corregimos problemas antes de analizar
-- ============================================================
-- ----------------------------------------------------------
-- 1.1 Valores nulos en columnas clave
-- ----------------------------------------------------------

-- Buscamos NULLs en columnas que no deberían tenerlos
-- ============================================================
-- AUDITORÍA DE CALIDAD DE DATOS: Control de Nulos en MySQL
-- ============================================================

SELECT
    'fact_mascotas'   AS tabla,
    COUNT(*)          AS total_filas,
    SUM(CASE WHEN nombre IS NULL THEN 1 ELSE 0 END)          AS nulos_nombre,
    SUM(CASE WHEN especie IS NULL THEN 1 ELSE 0 END)         AS nulos_especie,
    SUM(CASE WHEN fecha_adopcion IS NULL THEN 1 ELSE 0 END)  AS nulos_fecha
FROM fact_mascotas

UNION ALL

SELECT
    'dim_dueños'      AS tabla,
    COUNT(*)          AS total_filas,
    SUM(CASE WHEN nombre IS NULL THEN 1 ELSE 0 END)          AS nulos_nombre,
    SUM(CASE WHEN apellido IS NULL THEN 1 ELSE 0 END)        AS nulos_apellido, 
    SUM(CASE WHEN ingresos_anuales IS NULL THEN 1 ELSE 0 END) AS nulos_ingresos  
FROM dim_dueños; 

-- Corregimos NULLs en color (columna opcional pero queremos valor por defecto)
UPDATE fact_mascotas
SET color = 'desconocido'
WHERE color IS NULL;

-- Corregimos NULLs en enfermedad_cronica para análisis más claros
UPDATE dim_salud
SET enfermedad_cronica = 'ninguna'
WHERE enfermedad_cronica IS NULL;


-- ----------------------------------------------------------
-- 1.2 Registros duplicados
-- ----------------------------------------------------------

-- Detectamos mascotas con mismo nombre y mismo dueño (posible duplicado)
SELECT
    nombre,
    dueño_id,
    COUNT(*)    AS apariciones
FROM fact_mascotas
GROUP BY nombre, dueño_id;

-- Detección con RANK() para identificar cuál eliminar (el más reciente por ID)
SELECT
    mascota_id,
    nombre,
    dueño_id,
    RANK() OVER (
        PARTITION BY nombre, dueño_id
        ORDER BY mascota_id ASC
    ) AS rank_registro
FROM fact_mascotas
ORDER BY nombre, dueño_id;


-- ----------------------------------------------------------
-- 1.3 Outliers y valores fuera de rango
-- ----------------------------------------------------------

-- Mascotas con peso sospechosamente alto para su especie
-- Insight: detecta posibles errores de entrada de datos
SELECT
    mascota_id,
    nombre,
    especie,
    raza,
    peso_kg,
    CASE
        WHEN especie = 'gato'  AND peso_kg > 10  THEN 'ALERTA: peso muy alto para gato'
        WHEN especie = 'perro' AND peso_kg > 60  THEN 'ALERTA: peso muy alto para perro'
        WHEN peso_kg <= 0                         THEN 'ERROR: peso inválido'
        ELSE 'OK'
    END AS validacion_peso
FROM fact_mascotas
WHERE
    (especie = 'gato'  AND peso_kg > 10)
 OR (especie = 'perro' AND peso_kg > 60)
 OR peso_kg <= 0;

-- Mascotas con edad 0 (posibles cachorros o errores)
SELECT
    mascota_id,
    nombre,
    especie,
    edad_anios,
    fecha_adopcion,
    'Revisar: edad 0 puede ser cachorro o error de registro' AS nota
FROM fact_mascotas
WHERE edad_anios = 0;

-- Dueños con ingresos negativos (violación de regla de negocio)
SELECT dueño_id, nombre, ingresos_anuales
FROM dim_dueños
WHERE ingresos_anuales < 0;

-- Revisiones veterinarias en el futuro (error de fecha)
SELECT salud_id, ultima_revision
FROM dim_salud
WHERE ultima_revision > CURRENT_DATE;

-- CAST: Calculamos los años de diferencia y los convertimos a un entero positivo (UNSIGNED)
SELECT 
    -- Calculamos los años de diferencia y los convertimos a un entero positivo (UNSIGNED)
    CAST(DATEDIFF(CURDATE(), fecha_adopcion) / 365 AS UNSIGNED) AS años_desde_adopcion,
    COUNT(*) AS total_mascotas,
    SUM(CASE WHEN especie = 'perro' THEN 1 ELSE 0 END) AS perros,
    SUM(CASE WHEN especie = 'gato' THEN 1 ELSE 0 END) AS gatos
FROM fact_mascotas
GROUP BY años_desde_adopcion
ORDER BY años_desde_adopcion DESC;


-- ============================================================
-- BLOQUE 2: EDA DESCRIPTIVO
-- ============================================================
-- ----------------------------------------------------------
-- 2.1 Conteos generales
-- ----------------------------------------------------------
-- ¿Cuántas mascotas tenemos en total, por especie?
-- Insight: balance del dataset entre perros y gatos
SELECT
    especie,
    COUNT(*)                                    AS total,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct
FROM fact_mascotas
GROUP BY especie
ORDER BY total DESC;

-- Distribución por raza
SELECT
    especie,
    raza,
    COUNT(*) AS total
FROM fact_mascotas
GROUP BY especie, raza
ORDER BY especie, total DESC;

-- ----------------------------------------------------------
-- 2.2 Estadísticas de peso y edad
-- ----------------------------------------------------------
-- Estadísticas descriptivas de peso por especie
-- Insight: rango esperado para detectar outliers y entender el dataset
SELECT
    especie,
    COUNT(*)                    AS n,
    ROUND(AVG(peso_kg), 2)     AS peso_medio,
    MIN(peso_kg)                AS peso_min,
    MAX(peso_kg)                AS peso_max,
    ROUND(AVG(edad_anios), 1)  AS edad_media,
    MIN(edad_anios)             AS edad_min,
    MAX(edad_anios)             AS edad_max
FROM fact_mascotas
GROUP BY especie;

-- ----------------------------------------------------------
-- 2.3 Análisis temporal con funciones de fecha
-- ----------------------------------------------------------
-- ¿En qué año se adoptaron más mascotas?
-- Insight: tendencia de adopciones a lo largo del tiempo
SELECT 
    anio_adopcion,
    adopciones,
    SUM(adopciones) OVER (
        ORDER BY anio_adopcion
    ) AS adopciones_acumuladas
FROM (
    
    SELECT 
        CAST(YEAR(fecha_adopcion) AS UNSIGNED) AS anio_adopcion,
        COUNT(*) AS adopciones
    FROM fact_mascotas
    GROUP BY CAST(YEAR(fecha_adopcion) AS UNSIGNED) 
) subconsulta
ORDER BY anio_adopcion;

-- Antigüedad media de las mascotas en el hogar (en años completos)
SELECT
    especie,
    ROUND(AVG(
        DATEDIFF(CURDATE(), fecha_adopcion) / 365
    ), 1) AS anios_medio_con_dueño -- Mantenemos tu alias con ñ
FROM fact_mascotas
GROUP BY especie;

-- ============================================================
-- BLOQUE 3: CONSULTAS ANALÍTICAS DE NEGOCIO
-- ============================================================
-- ----------------------------------------------------------
-- Consulta 1: Gasto mensual total por especie (Optimizada con Función)
-- Insight: ¿cuánto cuesta de media mantener un perro vs un gato?
-- Valor: aprovecha la lógica de la función
-- ----------------------------------------------------------
SELECT
    fm.especie,
    COUNT(DISTINCT fm.mascota_id) AS num_mascotas,
    
    ROUND(AVG(
        IFNULL(ds.gasto_pienso_mes, 0) +
        IFNULL(ds.peluqueria_mes, 0)   +
        IFNULL(ds.guarderia_mes, 0)    +
        IFNULL(ds.seguro_medico_mes, 0)+
        IFNULL(ds.accesorios_mes, 0)
    ), 2) AS gasto_servicios_medio,
    
    ROUND(AVG(IFNULL(dsa.gasto_vet_anio, 0) / 12), 2) AS gasto_vet_medio_mes,
    
    -- Usamos la función para calcular el total sin repetir toda la suma matemática
    ROUND(AVG(fn_gasto_total_mascota(fm.mascota_id)), 2) AS gasto_total_medio_mes
FROM fact_mascotas fm
INNER JOIN dim_servicios ds ON fm.servicio_id = ds.servicio_id
INNER JOIN dim_salud dsa    ON fm.salud_id    = dsa.salud_id
GROUP BY fm.especie;

-- ----------------------------------------------------------
-- Consulta 2: Ranking de dueños por gasto total en mascotas
-- (usando la vista de negocio creada en 01_schema.sql)
-- Insight: identifica los clientes de mayor valor para
-- estrategias de fidelización o upselling de seguros
-- ----------------------------------------------------------

SELECT
    dueño,
    num_mascotas,
    gasto_mensual_total,
    gasto_vet_mensual_equiv,
    ROUND(gasto_mensual_total + gasto_vet_mensual_equiv, 2) AS gasto_total_mes,
    RANK() OVER (ORDER BY gasto_mensual_total DESC)          AS ranking_gasto
FROM v_gasto_por_dueño 
ORDER BY ranking_gasto;

-- ----------------------------------------------------------
-- Consulta 3: Razas que más gastan en servicios con CTES
-- Insight: datos para diseñar packs de servicios por raza
-- ----------------------------------------------------------

WITH gasto_por_raza AS (
    SELECT
        fm.especie,
        fm.raza,
        COUNT(*)                       AS num_mascotas,
        -- Sustituidos todos los COALESCE por IFNULL
        ROUND(AVG(
            IFNULL(ds.gasto_pienso_mes, 0) +
            IFNULL(ds.peluqueria_mes, 0)   +
            IFNULL(ds.seguro_medico_mes, 0)+
            IFNULL(ds.accesorios_mes, 0)
        ), 2)                          AS gasto_medio_mes
    FROM fact_mascotas fm
    INNER JOIN dim_servicios ds ON fm.servicio_id = ds.servicio_id
    GROUP BY fm.especie, fm.raza
),
ranking_razas AS (
    SELECT
        especie,
        raza,
        num_mascotas,
        gasto_medio_mes,
        RANK() OVER (PARTITION BY especie ORDER BY gasto_medio_mes DESC) AS rank_en_especie
    FROM gasto_por_raza
)
SELECT * FROM ranking_razas
ORDER BY especie, rank_en_especie;

-- ----------------------------------------------------------
-- Consulta 4: Correlación ingresos del dueño vs gasto en mascota
-- Usando LEFT JOIN para incluir dueños sin mascotas (si los hubiera)
-- Insight: ¿los dueños con más ingresos gastan más en sus mascotas?
-- Valor: segmentación para productos premium
-- ----------------------------------------------------------

SELECT
    CASE
        WHEN dd.ingresos_anuales < 25000  THEN 'Bajos (<25k)'
        WHEN dd.ingresos_anuales < 45000  THEN 'Medios (25-45k)'
        WHEN dd.ingresos_anuales < 65000  THEN 'Medios-altos (45-65k)'
        ELSE                                   'Altos (>65k)'
    END                                    AS tramo_ingreso,
    COUNT(DISTINCT dd.dueño_id)            AS num_dueños,    
    COUNT(fm.mascota_id)                   AS total_mascotas,
    ROUND(AVG(
        IFNULL(ds.gasto_pienso_mes, 0) +
        IFNULL(ds.peluqueria_mes, 0)   +
        IFNULL(ds.seguro_medico_mes, 0)+
        IFNULL(ds.accesorios_mes, 0)
    ), 2)                                  AS gasto_servicios_medio
FROM dim_dueños dd                                           
LEFT JOIN fact_mascotas fm ON dd.dueño_id    = fm.dueño_id   
LEFT JOIN dim_servicios ds ON fm.servicio_id = ds.servicio_id
GROUP BY tramo_ingreso
ORDER BY MIN(dd.ingresos_anuales);


-- ============================================================
-- BONUS: TRANSACCIÓN CON ROLLBACK DE EJEMPLO
-- Simulamos una actualización errónea y la revertimos
-- ============================================================

BEGIN;

-- Actualizamos por error el peso de TODOS los gatos
UPDATE fact_mascotas
SET peso_kg = 99.9
WHERE especie = 'gato';

-- Nos damos cuenta del error: hacemos ROLLBACK
ROLLBACK;

-- Verificamos que los datos están intactos
SELECT mascota_id, nombre, especie, peso_kg
FROM fact_mascotas
WHERE especie = 'gato'
ORDER BY mascota_id;
