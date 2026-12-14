# Pet Analysis — Proyecto SQL

## 1. Resumen del proyecto

Este proyecto construye una base de datos relacional para el análisis de mascotas (perros y gatos), sus dueños, hábitos de vida, servicios contratados y estado de salud.

El objetivo no es solo responder preguntas SQL aisladas, sino demostrar cómo se estructura un proyecto de datos real:

- modelo dimensional limpio con constraints y relaciones
- carga de datos con transacciones
- validación de calidad y detección de outliers
- capa semántica con vistas de negocio
- consultas analíticas documentadas con valor real

El proyecto está implementado en **MySQL** y es completamente reproducible desde cero ejecutando los tres scripts en orden.

---

## 2. Dominio del negocio

El modelo representa el ecosistema de una plataforma de servicios para mascotas. Cada registro central es una mascota, enriquecida con información sobre:

- quién es su dueño y cuál es su perfil socioeconómico
- en qué tipo de zona vive
- qué hábitos y rutinas tiene la mascota
- qué servicios y productos consume mensualmente
- cuál es su estado de salud e historial veterinario

Este modelo permite extraer insights sobre gasto, salud, geografía y comportamiento del cliente.

---

## 3. Estructura del proyecto

```
petcare_analytics/
  01_schema.sql       → creación de tablas, índices, vistas y función
  02_data.sql         → carga de datos con INSERT y operaciones DML
  03_eda.sql          → limpieza, EDA y consultas analíticas de negocio
  README.md           → este documento
  DiagramaEER.pdf
```

---

## 4. Modelo de datos

El modelo sigue una arquitectura dimensional con **1 tabla de hechos y 5 dimensiones**.

### Tabla de hechos


| Tabla           | Granularidad                    |
| --------------- | ------------------------------- |
| `fact_mascotas` | Una fila por mascota registrada |


### Tablas de dimensiones


| Tabla             | Qué representa                                                       |
| ----------------- | -------------------------------------------------------------------- |
| `dim_duenos`      | Datos personales y socioeconómicos del propietario                   |
| `dim_ubicacion`   | Ciudad, provincia, comunidad y tipo de zona geográfica               |
| `dim_estilo_vida` | Hábitos y rutinas diarias de la mascota                              |
| `dim_servicios`   | Gastos mensuales en pienso, peluquería, guardería y seguros          |
| `dim_salud`       | Historial veterinario, vacunas, enfermedades crónicas y gasto médico |


### Diagrama simplificado

```
dim_duenos ────────────┐
dim_ubicacion ─────────┤
dim_estilo_vida ───────┼──► fact_mascotas
dim_servicios ─────────┤
dim_salud ─────────────┘
```

---

## 5. Capas del proyecto

### Capa 1 — Modelo y esquema (`01_schema.sql`)

- Creación de las 6 tablas con PK, FK y constraints
- 3 índices con justificación de rendimiento
- 2 vistas de negocio (`v_resumen_mascotas`, `v_gasto_por_dueno`)
- 1 función (`fn_gasto_total_mascota`)

### Capa 2 — Datos (`02_data.sql`)

- 20 dueños, 10 ubicaciones, 15 perfiles de estilo de vida
- 20 perfiles de servicios, 20 perfiles de salud, 25 mascotas
- Uso de `BEGIN / COMMIT` para garantizar atomicidad
- Demostración de `UPDATE`, `DELETE` y `ROLLBACK`
- Datos con errores intencionales para demostrar validación

### Capa 3 — EDA y análisis (`03_eda.sql`)

Detección y corrección de nulos, duplicados y outliers

- EDA descriptivo con distribuciones y estadísticas
- 4 consultas analíticas documentadas con insights de negocio

---


## 6. Preguntas de negocio
El proyecto y el Análisis Exploratorio de Datos (EDA) se organizan en torno a cuatro preguntas estratégicas:

### Q1. ¿Cuál es el impacto económico medio mensual según la especie?
Determinar cuánto cuesta de media mantener un perro frente a un gaton para ayudar a ajustar precios de seguros y productos.

### Q2. ¿Quiénes son los dueños que más gastan y cuánto gastan?
Determinar mediante un ranking los dueños de mascotas que gastan más dinero en ellas.

### Q3. ¿Qué razas generan el mayor valor para el negocio?
Identificar las razas con mayor coste para el diseño de campañas de fidelización o upselling.

### Q4. ¿Influye el nivel socioeconómico en el cuidado de la mascota?
Analizar si el tramo de ingresos del dueño afecta directamente al gasto en servicios.

---

## 7. Hallazgos principales

### Hallazgo 1: Los perros generan un gasto mensual significativamente mayor que los gatos

Los perros gastan una media de 207 euros al mes, mientras que los gatos tienen un coste de 55 euros.

### Hallazgo 2: El top 5 de personas que más gastan superan los 300 euros al mes, todas mujeres.

El top 1 (Sofía, con 2 mascotas) gasta 567 euros mensuales.
El top 2 (Ana, con 2 mascotas) gasta 455 euros mensuales.
El top 3 (Carmen, con 1 mascotas) gasta 389 euros mensuales.
El top 4 (Elena, con 1 mascotas) gasta 340 euros mensuales.
El top 5 (Laura, con 2 mascotas) gasta 325 euros mensuales.


### Hallazgo 3: Las razas con mayores gastos:  

Gatos: La raza Persa y la Scottish Fold son las más caras con una media mensual de 75 y 43 euros respectivamente
Perros: Gran Danés (205 euros al mes) y Malamute de Alaska (187 euros al mes) son los cánidos con mayores gastos

### Hallazgo 4: Los dueños con mayor ingreso no son los que más gastan.
El grupo de ingresos medio (25k-45k) son los que tienen más mascotas y los que más gastan proporcionalmente (117 euros al mes).
El grupo de ingresos altos (>65k) son los que menos gastan en mascotas (43 euros al mes de media).
El grupo de ingresos bajos (<25k) gastan una media al mes de 85 euros en sus mascotas.
EL grupo de ingresos medio-alto(45k-65k) gastan una media de 43 euros al mes.

--- 
## 8. Técnicas SQL utilizadas


| Técnica                                                          | Dónde                       |
| ---------------------------------------------------------------- | --------------------------- |
| `CREATE TABLE`, `PRIMARY KEY`, `FOREIGN KEY`, `CHECK`, `DEFAULT` | `01_schema.sql`             |
| `CREATE INDEX` con justificación                                 | `01_schema.sql`             |
| `CREATE VIEW`                                                    | `01_schema.sql`             |
| `CREATE FUNCTION`                                     | `01_schema.sql`             |
| `INSERT`, `UPDATE`, `DELETE`                                     | `02_data.sql`               |
| `BEGIN / COMMIT / ROLLBACK`                                      | `02_data.sql`, `03_eda.sql` |
| `CAST`, funciones de fecha (`DATEDIFF`, `CURDATE`)               | `03_eda.sql`                |
| `IFNULL`, corrección de nulos                                    | `03_eda.sql`                |
| `GROUP BY`, `COUNT`, `SUM`, `AVG`, `STDDEV`                      | `03_eda.sql`                |
| `INNER JOIN`, `LEFT JOIN`                                        | `03_eda.sql`                |
| `CASE` y lógica condicional                                      | `03_eda.sql`                |
| Subqueries                                                       | `02_data.sql`, `03_eda.sql` |
| CTEs encadenadas (`WITH ... , ... AS`)                           | `03_eda.sql`                |
| Funciones ventana (`OVER`, `PARTITION BY`, `RANK`,)              | `03_eda.sql`                |
| `FILTER (WHERE ...)` en agregaciones                             | `03_eda.sql`                |


---

## 9. Cómo ejecutar el proyecto

### Requisitos

- Motor: MySQL
- DBeaver, TablePlus, MySQLWorkbench, etc.

### Pasos

```sql
-- 1. Crea la base de datos
CREATE DATABASE Mascotas_DB;

-- 2. Conéctate a ella y ejecuta en orden:
\i 01_schema.sql   -- crea tablas, índices, vistas y función
\i 02_data.sql     -- carga los datos
\i 03_eda.sql      -- ejecuta el análisis completo
```


---

## 10. Alcance y limitaciones

**Dentro del alcance:**

- Mascotas de especie perro y gato únicamente
- Datos ficticios generados para representar un modelo de negocio realista
- Gastos expresados en euros mensuales o anuales según el tipo

**Fuera del alcance:**

- Otras especies (reptiles, aves, roedores)
- Historial longitudinal de gastos


---

