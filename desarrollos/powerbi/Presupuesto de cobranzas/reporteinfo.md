# Presupuesto de cobranzas

## Informacion General
- **Area usuaria:** Cobranzas / Finanzas
- **Proposito:** Seguimiento de presupuesto de cobranzas mensual por vector de mora, analisis de saldo vencido y cumplimiento de objetivos
- **Frecuencia de actualizacion:** Mensual

## Tablas del Modelo

### Base Total
- **Fuente:** Power Query - Combinacion de tablas mensuales (10-2025, 11-2025, 12-2025)
- **Filtro:** Excluye tercerizados judiciales (FALLECIDO, GAVIÑO JUDICIAL, GESPO JUDICIAL, etc.) y denuncias activas
- **Columnas principales:**
  - Credito, Documento, Nombre, Empresa
  - Vector Mora, Vector Mora Reducido, Vector Pago, Vector Pago OK, DPD
  - Saldo Vencido, Saldo Total, Capital, Interes
  - Cobranza, Cobranza Capital, Cobranza Interes
  - Punitorios, Punitorios Cobrados, Punitorios Generados
  - Producto, Plan, Canal Venta, Canal Sin Finadi, Origen Credito
  - Fecha, Año mes calendario, Año mes operativo
  - 1er Vto. Imp., Fecha Liquidacion, FechaCancelacion
  - Vector de mora agrupado (calculada)

### Agosto-2023 (y otras tablas mensuales)
- **Fuente:** Tablas historicas de presupuesto
- **Columnas similares a Base Total para comparaciones

### Dim_Objetivo_VM
- **Fuente:** Excel SharePoint (Presupuesto de cobranzas - Jose Belizan.xlsx)
- **Proposito:** Objetivos de cobranza por vector de mora
- **Columnas:**
  - Vector mora
  - Objetivo (porcentaje de recupero)
  - Objetivo Punitorios

## Medidas DAX

### $Objetivo
Objetivo de cobranza ponderado por saldo vencido.
```dax
SUMX (
    'Base Total',
    [Saldo Vencido] * RELATED ( Dim_Objetivo_VM[Objetivo] )
)
```

### Obj. Punitorios
```dax
SUM ( Dim_Objetivo_VM[Objetivo Punitorios] ) * SUM ( 'Base Total'[Punitorios] )
```

### Cantidad
```dax
COUNT ( 'Base Total'[Credito] )
```

### Medidas de variacion mensual
- % FebvsEne, % MarvsFeb, % AbrvsMar, etc.: Variaciones porcentuales entre meses
- # FebvsEne, # MarvsFeb, etc.: Indicadores visuales (flechas arriba/abajo)

## Columnas Calculadas

### Vector de mora agrupado (Base Total)
Agrupa vectores de mora en categorias para analisis.

### Segmentacion de presupuestos
Segmenta creditos segun reglas de presupuesto.

## Relaciones
- Base Total[Vector Mora] -> Dim_Objetivo_VM[Vector mora] (Many to One)
- Base Total[Fecha] -> Tabla calendario (Many to One)

## Filtros Disponibles
- Vector de mora agrupado
- Vector Pago OK
- Canal Venta, Canal Sin Finadi
- Origen Credito
- Producto
- Fecha (Año/Mes)
- Segmentacion de presupuestos

## Notas
- El reporte tiene 4 paginas: resumen presupuesto, detalle por VM, analisis historico, y stock cancelaciones.
- Los objetivos se definen por vector de mora como porcentaje de recupero del saldo vencido.
- Se excluyen creditos en gestion judicial, fallecidos, quiebras y denuncias activas.
- El presupuesto contempla tanto cobranzas de capital/interes como punitorios.
