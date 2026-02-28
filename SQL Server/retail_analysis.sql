-- ============================================================
-- PROYECTO 1: ONLINE RETAIL II — ANÁLISIS DE VENTAS Y
-- COMPORTAMIENTO DE CLIENTES
-- Herramientas: Python | SQL Server | Power BI
-- Autor: Diego Tascon
-- Fecha: 2026
-- ============================================================

USE RetailAnalysis;

-- ============================================================
-- 1. EXPLORACIÓN DE ESTRUCTURA DE TABLAS
-- Objetivo: conocer nombres de columnas y tipos de datos
-- de todas las tablas cargadas en la base de datos
-- ============================================================

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'retail_transacciones',
    'retail_cancelaciones',
    'retail_rfm',
    'retail_rfm_resumen'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;


-- ============================================================
-- 2. VALIDACIÓN DE CARGA DE DATOS
-- Objetivo: confirmar que los registros importados desde Python
-- coinciden con los datos originales exportados
-- ============================================================

SELECT 'retail_transacciones'  AS Tabla, COUNT(*) AS Registros FROM retail_transacciones
UNION ALL
SELECT 'retail_cancelaciones',          COUNT(*) FROM retail_cancelaciones
UNION ALL
SELECT 'retail_rfm',                    COUNT(*) FROM retail_rfm
UNION ALL
SELECT 'retail_rfm_resumen',            COUNT(*) FROM retail_rfm_resumen;


-- ============================================================
-- 3. CORRECCIÓN DE DATOS
-- Objetivo: documentar las correcciones aplicadas durante
-- la fase de configuración de la base de datos.
-- Nota: estos comandos ya fueron ejecutados. Se documentan
--       aquí como registro formal del proceso de limpieza.
-- ============================================================

-- retail_transacciones: Price importado sin decimales
-- UPDATE retail_transacciones SET Price = Price / 100;
-- UPDATE retail_transacciones SET Revenue = Quantity * Price;

-- retail_cancelaciones: mismo problema en Price
-- UPDATE retail_cancelaciones SET Price = Price / 100;
-- UPDATE retail_cancelaciones SET Revenue = Quantity * Price;

-- retail_rfm: Monetary importado sin decimales.
-- Se resolvió agregando columna Monetary_Fixed como FLOAT,
-- convirtiendo con CAST(REPLACE(Monetary, ',', '.') AS FLOAT),
-- eliminando la columna original y renombrando la nueva.
-- ALTER TABLE retail_rfm ADD Monetary_Fixed FLOAT;
-- UPDATE retail_rfm SET Monetary_Fixed = CAST(REPLACE(Monetary, ',', '.') AS FLOAT);
-- ALTER TABLE retail_rfm DROP COLUMN Monetary;
-- EXEC sp_rename 'retail_rfm.Monetary_Fixed', 'Monetary', 'COLUMN';


-- ============================================================
-- 4. MÉTRICAS GENERALES DEL NEGOCIO
-- Objetivo: establecer los KPIs base que alimentarán
-- el dashboard en Power BI
-- ============================================================

SELECT
    COUNT(DISTINCT Invoice)                             AS Total_Facturas,
    COUNT(DISTINCT Customer_ID)                         AS Clientes_Unicos,
    COUNT(DISTINCT StockCode)                           AS Productos_Unicos,
    ROUND(SUM(Revenue), 2)                              AS Revenue_Total,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 2)    AS Ticket_Promedio
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0;


-- ============================================================
-- 5. TENDENCIA DE REVENUE MENSUAL
-- Objetivo: identificar patrones de crecimiento y
-- estacionalidad a lo largo del periodo 2009 - 2011
-- ============================================================

SELECT
    YearMonth,
    ROUND(SUM(Revenue), 2)      AS Revenue_Mensual,
    COUNT(DISTINCT Invoice)     AS Total_Facturas,
    COUNT(DISTINCT Customer_ID) AS Clientes_Activos
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0
GROUP BY YearMonth
ORDER BY YearMonth;


-- ============================================================
-- 6. COMPARATIVA DE REVENUE ANUAL
-- Objetivo: cuantificar el crecimiento interanual del negocio
-- Nota: 2009 se excluye por contar solo con diciembre
-- ============================================================

SELECT
    Year                                                AS Año,
    ROUND(SUM(Revenue), 2)                              AS Revenue_Total,
    COUNT(DISTINCT Invoice)                             AS Total_Facturas,
    COUNT(DISTINCT Customer_ID)                         AS Clientes_Activos,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 2)    AS Ticket_Promedio
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0
  AND Year IN (2010, 2011)
GROUP BY Year
ORDER BY Year;


-- ============================================================
-- 7. REVENUE POR DÍA DE LA SEMANA
-- Objetivo: identificar los días de mayor actividad comercial
-- para optimizar recursos operativos y campañas
-- ============================================================

SELECT
    DayOfWeek                                           AS Dia,
    ROUND(SUM(Revenue), 2)                              AS Revenue_Total,
    COUNT(DISTINCT Invoice)                             AS Total_Facturas,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 2)    AS Ticket_Promedio
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0
GROUP BY DayOfWeek
ORDER BY Revenue_Total DESC;


-- ============================================================
-- 8. TOP 10 PRODUCTOS POR REVENUE
-- Objetivo: identificar los productos de mayor contribución
-- al revenue total del negocio
-- ============================================================

SELECT TOP 10
    Description                         AS Producto,
    ROUND(SUM(Revenue), 2)              AS Revenue_Total,
    SUM(Quantity)                       AS Unidades_Vendidas,
    ROUND(AVG(Price), 2)                AS Precio_Promedio,
    COUNT(DISTINCT Invoice)             AS Total_Facturas
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0
GROUP BY Description
ORDER BY Revenue_Total DESC;


-- ============================================================
-- 9. TOP 10 PRODUCTOS POR VOLUMEN DE UNIDADES
-- Objetivo: identificar productos de alta rotación y
-- contrastar con el ranking por revenue
-- ============================================================

SELECT TOP 10
    Description                         AS Producto,
    SUM(Quantity)                       AS Unidades_Vendidas,
    ROUND(SUM(Revenue), 2)              AS Revenue_Total,
    ROUND(AVG(Price), 2)                AS Precio_Promedio,
    COUNT(DISTINCT Invoice)             AS Total_Facturas
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0
GROUP BY Description
ORDER BY Unidades_Vendidas DESC;


-- ============================================================
-- 10. REVENUE POR PAÍS (TOP 10 EXCLUYENDO UK)
-- Objetivo: identificar los mercados internacionales
-- de mayor valor y potencial de expansión comercial
-- ============================================================

SELECT TOP 10
    Country                             AS Pais,
    ROUND(SUM(Revenue), 2)              AS Revenue_Total,
    COUNT(DISTINCT Invoice)             AS Total_Facturas,
    COUNT(DISTINCT Customer_ID)         AS Clientes_Unicos,
    ROUND(AVG(Price), 2)                AS Precio_Promedio
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0
  AND Country != 'United Kingdom'
GROUP BY Country
ORDER BY Revenue_Total DESC;


-- ============================================================
-- 11. PARTICIPACIÓN UK VS MERCADOS INTERNACIONALES
-- Objetivo: dimensionar la dependencia geográfica del negocio
-- y el peso del mercado doméstico frente al internacional
-- ============================================================

SELECT
    CASE
        WHEN Country = 'United Kingdom' THEN 'United Kingdom'
        ELSE 'Internacional'
    END                                             AS Mercado,
    ROUND(SUM(Revenue), 2)                          AS Revenue_Total,
    COUNT(DISTINCT Invoice)                         AS Total_Facturas,
    COUNT(DISTINCT Customer_ID)                     AS Clientes_Unicos,
    ROUND(SUM(Revenue) * 100.0 /
          SUM(SUM(Revenue)) OVER(), 2)              AS Pct_Revenue
FROM retail_transacciones
WHERE Quantity > 0
  AND Price > 0
GROUP BY
    CASE
        WHEN Country = 'United Kingdom' THEN 'United Kingdom'
        ELSE 'Internacional'
    END
ORDER BY Revenue_Total DESC;


-- ============================================================
-- 12. ANÁLISIS DE CANCELACIONES
-- Objetivo: cuantificar el impacto de las cancelaciones
-- en el revenue y su distribución por país y producto
-- ============================================================

-- Revenue perdido por cancelaciones
SELECT
    COUNT(DISTINCT Invoice)                 AS Total_Cancelaciones,
    COUNT(DISTINCT Customer_ID)             AS Clientes_con_Cancelaciones,
    ROUND(SUM(ABS(Quantity) * Price), 2)    AS Revenue_Perdido
FROM retail_cancelaciones;

-- Top 10 países con más cancelaciones
SELECT TOP 10
    Country                                 AS Pais,
    COUNT(DISTINCT Invoice)                 AS Total_Cancelaciones,
    ROUND(SUM(ABS(Quantity) * Price), 2)    AS Revenue_Perdido
FROM retail_cancelaciones
GROUP BY Country
ORDER BY Total_Cancelaciones DESC;

-- Top 10 productos más cancelados
SELECT TOP 10
    Description                             AS Producto,
    SUM(ABS(Quantity))                      AS Unidades_Canceladas,
    ROUND(SUM(ABS(Quantity) * Price), 2)    AS Revenue_Perdido,
    COUNT(DISTINCT Invoice)                 AS Total_Cancelaciones
FROM retail_cancelaciones
WHERE Description IS NOT NULL
GROUP BY Description
ORDER BY Unidades_Canceladas DESC;


-- ============================================================
-- 13. SEGMENTACIÓN RFM — DISTRIBUCIÓN POR SEGMENTO
-- Objetivo: cuantificar clientes y revenue por segmento
-- para identificar grupos prioritarios de acción comercial
-- ============================================================

SELECT
    Segment                                         AS Segmento,
    COUNT(Customer_ID)                              AS Total_Clientes,
    ROUND(SUM(Monetary), 2)                         AS Revenue_Total,
    ROUND(AVG(Recency), 0)                          AS Recencia_Promedio,
    ROUND(AVG(Frequency), 1)                        AS Frecuencia_Promedio,
    ROUND(AVG(Monetary), 2)                         AS Monetary_Promedio,
    ROUND(COUNT(Customer_ID) * 100.0 /
          SUM(COUNT(Customer_ID)) OVER(), 2)        AS Pct_Clientes,
    ROUND(SUM(Monetary) * 100.0 /
          SUM(SUM(Monetary)) OVER(), 2)             AS Pct_Revenue
FROM retail_rfm
GROUP BY Segment
ORDER BY Revenue_Total DESC;
