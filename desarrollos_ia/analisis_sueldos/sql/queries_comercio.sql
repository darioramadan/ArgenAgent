-- ============================================================================
-- QUERIES INVESTIGACION - ORIGEN OPERACION = COMERCIO
-- Fecha: 26/12/2024
-- Problema: 34-45% de IngresoNeto en cero (vs 0.3-1% en otros canales)
-- ============================================================================

-- ============================================================================
-- 1. RESUMEN GENERAL COMERCIO
-- ============================================================================

SELECT
    'COMERCIO' AS Canal,
    COUNT(*) AS TotalRegistros,
    COUNT(DISTINCT PersonaId) AS PersonasUnicas,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS IngresoNetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) AS IngresoConsCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio';

-- ============================================================================
-- 2. COMERCIO vs OTROS CANALES (comparativa)
-- ============================================================================

SELECT
    OrigenOperacion,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) AS ConsCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
GROUP BY OrigenOperacion
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 3. COMERCIO - APERTURA POR SUCURSAL
-- ============================================================================

SELECT TOP 20
    Sucursal,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) AS ConsCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio'
GROUP BY Sucursal
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 4. COMERCIO - APERTURA POR EMPLEADOR
-- ============================================================================

SELECT TOP 20
    ISNULL(EmpleadorCredito, 'SIN EMPLEADOR') AS Empleador,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) AS ConsCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio'
GROUP BY ISNULL(EmpleadorCredito, 'SIN EMPLEADOR')
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 5. COMERCIO - EVOLUCION TEMPORAL (por mes)
-- ============================================================================

SELECT
    YEAR(FechaIngreso) AS Anio,
    MONTH(FechaIngreso) AS Mes,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio'
GROUP BY YEAR(FechaIngreso), MONTH(FechaIngreso)
ORDER BY YEAR(FechaIngreso) DESC, MONTH(FechaIngreso) DESC;

-- ============================================================================
-- 6. COMERCIO - SITUACION LABORAL (donde viene el problema?)
-- ============================================================================

SELECT
    ISNULL(SituacionLaboralCredito, 'SIN DATO') AS SituacionLaboral,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio'
GROUP BY ISNULL(SituacionLaboralCredito, 'SIN DATO')
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 7. COMERCIO - CANAL DE VENTA
-- ============================================================================

SELECT
    CanalVenta,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio'
GROUP BY CanalVenta
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 8. COMERCIO - PRODUCTO
-- ============================================================================

SELECT
    Producto,
    COUNT(*) AS Total,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio'
GROUP BY Producto
ORDER BY COUNT(*) DESC;

-- ============================================================================
-- 9. COMERCIO - MUESTRA DE REGISTROS CON INGRESO = 0
-- ============================================================================

SELECT TOP 100
    PersonaId,
    FechaIngreso,
    Sucursal,
    CanalVenta,
    Producto,
    ISNULL(EmpleadorCredito, 'SIN EMPLEADOR') AS Empleador,
    SituacionLaboralCredito,
    Ingresos AS IngresoNeto,
    IngresoBase AS IngresoConsiderado
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND OrigenOperacion = 'Comercio'
    AND Ingresos = 0
ORDER BY FechaIngreso DESC;

-- ============================================================================
-- 10. COMERCIO - ULTIMO REGISTRO POR PERSONA (para ver el impacto real)
-- ============================================================================

WITH UltimoRegistro AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY PersonaId ORDER BY FechaIngreso DESC) AS rn
    FROM SmarterFinancial.dbo.BaseCompletaDiaria
    WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
        AND OrigenOperacion = 'Comercio'
)
SELECT
    COUNT(*) AS TotalPersonas,
    SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) AS NetoCero,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero,
    SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) AS ConsCero,
    CAST(SUM(CASE WHEN IngresoBase = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConsCero
FROM UltimoRegistro
WHERE rn = 1;

-- ============================================================================
-- 11. COMERCIO vs OTROS - MISMO EMPLEADOR (para ver si es problema del canal)
-- ============================================================================

-- Compara calidad por empleador entre Comercio y otros canales
SELECT
    ISNULL(EmpleadorCredito, 'SIN EMPLEADOR') AS Empleador,
    OrigenOperacion,
    COUNT(*) AS Total,
    CAST(SUM(CASE WHEN Ingresos = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctNetoCero
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
    AND ISNULL(EmpleadorCredito, 'SIN EMPLEADOR') IN (
        SELECT TOP 10 ISNULL(EmpleadorCredito, 'SIN EMPLEADOR')
        FROM SmarterFinancial.dbo.BaseCompletaDiaria
        WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
            AND OrigenOperacion = 'Comercio'
        GROUP BY ISNULL(EmpleadorCredito, 'SIN EMPLEADOR')
        ORDER BY COUNT(*) DESC
    )
GROUP BY ISNULL(EmpleadorCredito, 'SIN EMPLEADOR'), OrigenOperacion
ORDER BY ISNULL(EmpleadorCredito, 'SIN EMPLEADOR'), OrigenOperacion;

-- ============================================================================
-- 12. COMERCIO - PERSONAS CON REGISTROS EN MULTIPLES CANALES
-- ============================================================================

-- Busca personas que tienen Comercio con Ingreso=0 pero otros canales con Ingreso>0
WITH PersonasComercio AS (
    SELECT DISTINCT PersonaId
    FROM SmarterFinancial.dbo.BaseCompletaDiaria
    WHERE PersonaId IN (SELECT DISTINCT personaid FROM BasesExternas.ML.vw_filtro_ml)
        AND OrigenOperacion = 'Comercio'
        AND Ingresos = 0
)
SELECT
    OrigenOperacion,
    COUNT(*) AS Registros,
    SUM(CASE WHEN Ingresos > 0 THEN 1 ELSE 0 END) AS ConIngresoNeto,
    CAST(SUM(CASE WHEN Ingresos > 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS PctConIngreso
FROM SmarterFinancial.dbo.BaseCompletaDiaria
WHERE PersonaId IN (SELECT PersonaId FROM PersonasComercio)
GROUP BY OrigenOperacion
ORDER BY COUNT(*) DESC;
