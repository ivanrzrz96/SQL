/* =========================================================
TAREA FINAL - BASES DE DATOS SQL
CASO: SMART DESK

Alumno: Ivan Ricardo Ramirez Ramirez
========================================================= */


/* =========================================================
CONFIGURACIÓN DEL CONTEXTO
========================================================= */

-- Seleccionar base de datos y esquema
USE WAREHOUSE BEETLE_WH;
USE DATABASE UCM;
USE SCHEMA SMART_DESK;

-- Exploración inicial de las tablas
SELECT * FROM ACCOUNTS;
SELECT * FROM SALES;
SELECT * FROM FORECASTS;
SELECT * FROM TARGETS;


/* =========================================================
CONSULTAS
========================================================= */


/* ---------------------------------------------------------
1. Análisis de Ventas y Beneficio por Categoría de Producto
--------------------------------------------------------- */

-- Escribir aquí la consulta SQL del ejercicio 1

-- ANALISIS CONSOLIDADO POR CATEGORÍA)
SELECT 
    CATEGORY AS CATEGORIA,
    SUM(maintenance) AS TOTAL_MANTENIMIENTO,
    SUM(PRODUCT) AS TOTAL_PRODUCTO,
    SUM(PARTS) AS TOTAL_PARTES,
    SUM(SUPPORT) AS TOTAL_SOPORTE,
    SUM(TOTAL) AS TOTAL_VENTAS,
    SUM (UNITS_SOLD) AS TOTAL_DE_UNIDADES_VENDIDAS,
    SUM(PROFIT) AS BENEFICIO_TOTAL
FROM SALES
WHERE ACCOUNT = 'Adabs Entertainment' AND YEAR = 2020
GROUP BY CATEGORY
ORDER BY BENEFICIO_TOTAL DESC;

--ANALISIS REGISTROS INDIVIDUALES
SELECT CATEGORY AS CATEGORIA,
    MAINTENANCE AS MANTENIMIENTO,
    PRODUCT AS PRODUCTO,
    PARTS AS PARTES,
    SUPPORT AS SOPORTE,
    TOTAL AS VENTAS,
    UNITS_SOLD AS UNIDADES_VENDIDAS ,
    PROFIT AS BENEFICIO_TOTAL
FROM SALES
WHERE ACCOUNT = 'Adabs Entertainment' AND YEAR = 2020
ORDER BY BENEFICIO_TOTAL DESC;

/* ---------------------------------------------------------
2. Comparación de Rendimiento por País en Regiones APAC y EMEA
--------------------------------------------------------- */

SELECT 
    REGION,
    COUNTRY,
    AVG(TOTAL) AS INGRESO_PROMEDIO, 
    AVG(UNITS_SOLD) AS UNIDADES_VENDIDAS_PROMEDIO,
    AVG(PROFIT) AS BENEFICIO_PROMEDIO,
    STDDEV(S.PROFIT) AS DESVIACION_ESTANDAR_BENEFICIO
FROM SALES AS S
JOIN ACCOUNTS AS A ON S.ACCOUNT = A.ACCOUNT
WHERE A.REGION IN ('APAC','EMEA')
GROUP BY A.REGION,A.COUNTRY
ORDER BY A.REGION ASC , BENEFICIO_PROMEDIO DESC,DESVIACION_ESTANDAR_BENEFICIO ASC;

--SACAMOS DESVIACION ESTANDAR PARA SABER QUE TAN ESTABLE ES DICHO PAIS Y AGREGARLO A LAS REFLEXIONES FINALES 
--(DESVIACION ESTANDAR ALTA ES INESTABLE, DESVIACION ESTANDAR BAJA ES ESTABLE)


/* ---------------------------------------------------------
3. Análisis del Beneficio Total por Industria
Estudio de Clientes en Etapa de Compromiso
--------------------------------------------------------- */

-- CUENTAS COMMIT CON > 500K
WITH CUENTAS AS (
SELECT ACCOUNT
FROM FORECASTS
WHERE PREDICTION_CATEGORY = 'Commit' AND FORECAST > 500000
)


SELECT INDUSTRY,
COUNT(DISTINCT S.ACCOUNT) AS NUMERO_DE_CLIENTES,
SUM(PROFIT) AS BENEFICIO_TOTAL,
CASE
    WHEN BENEFICIO_TOTAL > 1000000 THEN 'ALTO'
    ELSE 'NORMAL'
END AS CATEGORIA_BENEFICIO
FROM SALES AS S
JOIN ACCOUNTS AS A
    ON A.ACCOUNT = S.ACCOUNT
WHERE S.ACCOUNT IN (SELECT ACCOUNT FROM CUENTAS)
GROUP BY A.INDUSTRY
ORDER BY BENEFICIO_TOTAL DESC;


/* ---------------------------------------------------------
4. Análisis Trimestral Real vs Target (2019–2021)
--------------------------------------------------------- */

WITH Datos_Base AS (
    SELECT
    T.YEAR,
    T.QUARTER_OF_YEAR,

    
    SUM(S.TOTAL) AS Total_Real_Sales,
    T.TARGET_TOTAL,
    
    SUM(S.PROFIT) AS Total_Real_Profit,
    T.TARGET_PROFIT
    
    FROM SALES AS S
    JOIN TARGETS AS T
        ON T.YEAR = S.YEAR AND S.QUARTER = T.QUARTER_OF_YEAR
    GROUP BY T.YEAR, T.QUARTER_OF_YEAR,T.TARGET_TOTAL,TARGET_PROFIT
    --ORDER BY T.YEAR ASC, T.QUARTER_OF_YEAR ASC;  
)

SELECT
    YEAR,
    QUARTER_OF_YEAR,
    Total_Real_Sales,
    Target_Total,
    (Total_Real_Sales - Target_Total) AS VARIACION_VENTAS,

    Total_Real_Profit,
    Target_Profit,
    (Total_Real_Profit - Target_Profit) AS VARIACION_BENEFICIO,
   CASE 
        WHEN (Total_Real_Profit / Target_Profit) > (Total_Real_Sales / Target_Total) 
            THEN 'EFICIENTE: Alta rentabilidad'
        ELSE 'Gasto operativo absorbe margen'
    END AS DIAGNOSTICO,
    
   CASE 
     WHEN (Total_Real_Sales / NULLIF(Target_Total, 0)) >= 1 THEN 'Meta Alcanzada'
     WHEN (Total_Real_Sales / NULLIF(Target_Total, 0)) >= 0.8 THEN 'Cerca del Objetivo'
     ELSE 'Brecha Crítica: Revisar Presupuesto'
    END AS EVALUACION_ESTRATEGICA 
FROM DATOS_BASE
ORDER BY 1 ASC, 2 ASC;

-- WHEN PARA OBTENER COLUMNAS CON DATOS QUE ME AYUDEN PARA MI REFLEXION.
--EN ESTE CASO CONOCER SI SE CUMPLIO LA META DE MANERA LIMPIA O SE GASTO DE MAS PARA LLEGAR A ESA META COMO
--POR EJEMPLO EN DESCUENTOS O PUBLICIDAD

/* =========================================================
CASO PRÁCTICO: Ley de Pareto en Smart Desk
========================================================= */

/* ---------------------------------------------------------
1. Pregunta de Negocio
--------------------------------------------------------- */

-- ¿Existe un riesgo de concentración de ingresos en Smart Desk?


/* ---------------------------------------------------------
2. Análisis Exploratorio
--------------------------------------------------------- */

WITH TOTAL AS(
SELECT SUM (PROFIT) AS TOTAL_PROFIT
FROM SALES
),
ANALISIS_CATEGORIA AS (
SELECT 
    CATEGORY,
    SUM(PROFIT) AS TOTAL_CATEGORY
FROM SALES
GROUP BY CATEGORY
)




/* ---------------------------------------------------------
3. Respuesta a la Pregunta de Negocio (SQL)
--------------------------------------------------------- */

SELECT 
    C.CATEGORY,
    C.TOTAL_CATEGORY AS TOTAL_POR_CATEGORIA,
    ROUND((C.TOTAL_CATEGORY / T.TOTAL_PROFIT)*100,2) AS PORCENTAJE,
CASE
    WHEN PORCENTAJE >= 20 THEN 'CATEGORIA DOMINANTE'
    ELSE 'CATEGORIA COMPLEMENTARIA'
END AS CLASIFICACION_PARETO
FROM TOTAL AS T, ANALISIS_CATEGORIA AS C
ORDER BY PORCENTAJE DESC;


/* ---------------------------------------------------------
4. Reflexión y Sugerencia de Estrategias
(ESTA PARTE SE DESARROLLA ÚNICAMENTE EN EL PDF)
--------------------------------------------------------- */