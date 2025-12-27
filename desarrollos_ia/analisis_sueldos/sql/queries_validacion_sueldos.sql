-- ============================================================================
-- QUERIES DE VALIDACION - ANALISIS SUELDOS
-- Fecha: 11/12/2024
-- Tabla: SmarterFinancial.dbo.BaseCompletaDiaria
-- Vista: ml.vw_analisis_sueldos_bna
-- ============================================================================

-- ============================================================================
-- 1. CONTEOS GENERALES
-- ============================================================================

-- Total registros y personas únicas
SELECT
    COUNT(*) AS TotalRegistros,
    COUNT(DISTINCT PersonaId) AS PersonasUnicas
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml);

-- ============================================================================
-- 2. COMPLETITUD DE INGRESOS (TODOS LOS REGISTROS)
-- ============================================================================

-- IngresoNeto (columna Ingresos)
SELECT
    'IngresoNeto' AS Campo,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS EnCero,
    SUM(CASE WHEN Ingresos IS NULL THEN 1 ELSE 0 END) AS Nulos,
    SUM(CASE WHEN Ingresos > 0 THEN 1 ELSE 0 END) AS ConValor,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
UNION ALL
-- IngresoConsiderado (columna IngresoBase)
SELECT
    'IngresoConsiderado',
    COUNT(*),
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN IngresoBase IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN IngresoBase > 0 THEN 1 ELSE 0 END),
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2))
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml);

-- ============================================================================
-- 3. COMPLETITUD POR ULTIMO REGISTRO (dedup por PersonaId)
-- ============================================================================

WITH UltimoRegistro AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY PersonaId ORDER BY FechaIngreso DESC) AS rn
    FROM SmarterFinancial.dbo.BaseCompletaDiaria
    WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
)
SELECT
    'IngresoNeto' AS Campo,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS EnCero,
    SUM(CASE WHEN Ingresos IS NULL THEN 1 ELSE 0 END) AS Nulos,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctCero
FROM UltimoRegistro WHERE rn = 1
UNION ALL
SELECT
    'IngresoConsiderado',
    COUNT(*),
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN IngresoBase IS NULL THEN 1 ELSE 0 END),
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2))
FROM UltimoRegistro WHERE rn = 1;

-- ============================================================================
-- 4. DISTRIBUCION POR BUCKETS
-- ============================================================================

-- Bucket IngresoNeto
SELECT
    CASE
        WHEN Ingresos < 100000 THEN '0 - 100k'
        WHEN Ingresos < 200000 THEN '100k - 200k'
        WHEN Ingresos < 300000 THEN '200k - 300k'
        WHEN Ingresos < 400000 THEN '300k - 400k'
        WHEN Ingresos < 500000 THEN '400k - 500k'
        WHEN Ingresos < 1000000 THEN '500k - 1M'
        WHEN Ingresos < 2000000 THEN '1M - 2M'
        ELSE '>= 2M'
    END AS Bucket,
    COUNT(*) AS Cantidad,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
GROUP BY CASE
        WHEN Ingresos < 100000 THEN '0 - 100k'
        WHEN Ingresos < 200000 THEN '100k - 200k'
        WHEN Ingresos < 300000 THEN '200k - 300k'
        WHEN Ingresos < 400000 THEN '300k - 400k'
        WHEN Ingresos < 500000 THEN '400k - 500k'
        WHEN Ingresos < 1000000 THEN '500k - 1M'
        WHEN Ingresos < 2000000 THEN '1M - 2M'
        ELSE '>= 2M'
    END
ORDER BY MIN(ISNULL(Ingresos,0));

-- ============================================================================
-- 5. APERTURA POR EMPLEADOR (TOP 15)
-- ============================================================================

-- Todos los registros
SELECT TOP 15
    ISNULL(EmpleadorCredito, 'SIN EMPLEADOR') AS Empleador,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoEnCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) AS ConsEnCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
GROUP BY ISNULL(EmpleadorCredito, 'SIN EMPLEADOR')
ORDER BY COUNT(*) DESC;

-- Ultimo registro por persona
WITH UltimoRegistro AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY PersonaId ORDER BY FechaIngreso DESC) AS rn
    FROM SmarterFinancial.dbo.BaseCompletaDiaria
    WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
)
SELECT TOP 15
    ISNULL(EmpleadorCredito, 'SIN EMPLEADOR') AS Empleador,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoEnCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) AS ConsEnCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM UltimoRegistro WHERE rn = 1
GROUP BY ISNULL(EmpleadorCredito, 'SIN EMPLEADOR')
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 6. DETECCION DE OUTLIERS
-- ============================================================================

-- Outliers IngresoNeto > $10M (errores)
SELECT
    PersonaId, Ingresos AS IngresoNeto, IngresoBase AS IngresoConsiderado,
    EmpleadorCredito, FechaIngreso
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND Ingresos > 10000000
ORDER BY Ingresos DESC;

-- Patrones sospechosos (valores repetitivos tipo 1111111111)
SELECT
    Ingresos, COUNT(*) AS Cantidad
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND (Ingresos > 10000000
         OR CAST(Ingresos AS VARCHAR) LIKE '%1111111%'
         OR CAST(Ingresos AS VARCHAR) LIKE '%2222222%'
         OR CAST(Ingresos AS VARCHAR) LIKE '%8888888%')
GROUP BY Ingresos
ORDER BY Ingresos DESC;

-- ============================================================================
-- 7. MATRIZ CRUZADA NETO vs CONSIDERADO (casos problematicos)
-- ============================================================================

-- Neto > 200k pero Considerado = 0
SELECT
    CASE
        WHEN Ingresos < 300000 THEN '200k-300k'
        WHEN Ingresos < 400000 THEN '300k-400k'
        WHEN Ingresos < 500000 THEN '400k-500k'
        WHEN Ingresos < 1000000 THEN '500k-1M'
        ELSE '>= 1M'
    END AS BucketNeto,
    COUNT(*) AS CantConConsideradoCero,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND Ingresos >= 200000
    AND (IngresoBase = 0 OR IngresoBase IS NULL)
GROUP BY CASE
        WHEN Ingresos < 300000 THEN '200k-300k'
        WHEN Ingresos < 400000 THEN '300k-400k'
        WHEN Ingresos < 500000 THEN '400k-500k'
        WHEN Ingresos < 1000000 THEN '500k-1M'
        ELSE '>= 1M'
    END
ORDER BY MIN(Ingresos);

-- ============================================================================
-- 8. VALORES MAS FRECUENTES (detectar defaults)
-- ============================================================================

-- Top 20 valores IngresoNeto
SELECT TOP 20 Ingresos, COUNT(*) AS Cantidad
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
GROUP BY Ingresos
ORDER BY COUNT(*) DESC;

-- Top 20 valores IngresoConsiderado
SELECT TOP 20 IngresoBase, COUNT(*) AS Cantidad
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
GROUP BY IngresoBase
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 9. COMPARATIVA TEMPORAL (calidad por fecha)
-- ============================================================================

SELECT
    YEAR(FechaIngreso) AS Anio,
    MONTH(FechaIngreso) AS Mes,
    COUNT(*) AS Total,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
GROUP BY YEAR(FechaIngreso), MONTH(FechaIngreso)
ORDER BY YEAR(FechaIngreso) DESC, MONTH(FechaIngreso) DESC;
