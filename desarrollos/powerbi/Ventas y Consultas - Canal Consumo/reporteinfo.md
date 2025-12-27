# Ventas y Consultas - Canal Consumo

## Informacion General
- **Area usuaria:** Comercial / Canal Consumo
- **Proposito:** Seguimiento de ventas, consultas al motor de scoring, productividad de ejecutivos y cumplimiento de objetivos del canal consumo
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Base total
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Filtro:** Origen Credito = 'CONSUMO', Fecha Liquidacion V.Consumo >= 2021-04-01, excluye botones de arrepentimiento
- **Columnas principales:**
  - Credito, CreditoId, Documento, Nombre
  - Capital, Interes, Producto, Plan
  - Canal Venta, Canal Sin Finadi, Origen Credito
  - Vector Mora, Vector Mora Reducido, Saldo Capital, Saldo Total
  - Fecha, Fecha Liquidacion, Fecha Liquidacion OK
  - Actividad Laboral, Medio de cobro, Categoria
  - Caida Primera Cuota, Caida Segunda Cuota, Caida Tercera Cuota (calculadas)

### BCD (BaseCompletaDiaria)
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria
- **Proposito:** Base completa con campos adicionales
- **Columnas:**
  - Camapaña, Plan, Estado, Situacion Laboral
  - Edad agrupada (calculada)

### Base motor
- **Fuente:** SQL Server - BasesExternas.dbo.ConsultasMotorSiisaConsumoComercioView2
- **Proposito:** Consultas al motor de scoring SIISA
- **Columnas:**
  - PersonaId, CreditoId, Fecha, RespuestaMotorId, Resultado, Estado
  - CuotaMaxima, Oferta, TopeProducto, GrupoBanco
  - Canal, PlanAsignado, pol_SucursalPredeterminada
  - Fecha_test, Canal Resumido2, Canal_Region, Venta Argen (calculadas)
  - Cantidad Consultas 2, ConsultasAprobadas2, ConsultasRechazadas2, ConsultasError2 (calculadas)
  - %Aprobacion2, %Rechazados2, % Conv 3, Monto vendido, Cantidad vendida (calculadas)

### Productividad
- **Fuente:** SQL Server - SmarterFinancial + BasesExternas
- **Proposito:** Productividad de ejecutivos por creditos activados
- **Columnas:**
  - CreditoId, Fecha Act Pago Pendiente, Fecha Act Pago Pendiente OP
  - Responsable, Nombre, Origen Credito, Capital, Producto
  - Cantidad Productividad, Capital productividad (calculadas)

### Objetivos
- **Fuente:** Excel SharePoint (Objetivos.xlsx)
- **Filtro:** Sucursal = 'CANAL CONSUMO'
- **Columnas:**
  - Sucursal, Objetivo, Fecha, Canal Proyectado

### Consumo Objetivo
- **Fuente:** Excel SharePoint (Objetivos.xlsx - Hoja Consumo)
- **Proposito:** Objetivos por ejecutivo
- **Columnas:**
  - Ejecutivo, Ejecutivo agrupado, Objetivo

### Origen
- **Fuente:** Tabla calculada DISTINCT(Base total[Canal Sin Finadi])
- **Columnas:**
  - Canal Sin Finadi, Canañ_Region, Canal_Agrupado

### Tabla_Fechas
- **Fuente:** Tabla calculada CALENDAR
- **Columnas:**
  - Date, Inicio mes, Weeknum

### Provincia canal
- **Fuente:** SQL Server - SmarterFinancial
- **Proposito:** Provincia de cada canal de venta

### GruposComerciales
- **Fuente:** SQL Server - BasesExternas + SmarterFinancial
- **Proposito:** Grupo comercial por canal

### Dim Feriados
- **Fuente:** Excel SharePoint (FeriadosDim.xlsx)

### Botones
- **Fuente:** SQL Server - SmarterFinancial.dbo.NotasCredito
- **Proposito:** Excluir botones de arrepentimiento

## Medidas DAX

### Cantidad
```dax
COUNT ( 'Base total'[Credito] )
```

### Capital colocado
```dax
SUM ( 'Base total'[Capital] )
```

### Monto Promedio
```dax
[Capital colocado] / [Cantidad]
```

### Promedio Capital
Promedio de capital por credito.

### Importe Cuota Promedio
Promedio del importe de cuota.

### Intereses generados
```dax
SUM ( 'Base total'[Interes] )
```

### Objetivo
```dax
SUM ( Objetivos[Objetivo] )
```

### Real/ Objetivo
```dax
[Capital colocado] / [Objetivo]
```

### Pendiente
```dax
IF ( [Real/ Objetivo] >= 1, 0, [Objetivo] - [Capital colocado] )
```

### $ Proyectado
Capital proyectado a fin de mes.

### Proyectado/Objetivo
Porcentaje de cumplimiento proyectado.

### Deberia vender
Venta diaria necesaria para cumplir.

### %Cumplimiento
Porcentaje de cumplimiento de objetivo.

### Falta por vender
Capital pendiente para cumplir objetivo.

### CantidadEjecutivo / CantidadEfectivoexpress
Cantidad de creditos por ejecutivo/producto.

### Medidas de Caida
- Caida primera cuota 3, Caida segunda cuota 3, Caida tercera cuota 3
- Casos caidos en segunda cuota

### Medidas de VM
- VM Total +30: Porcentaje con VM >= 1
- VM Capital: Porcentaje sobre capital

### Medidas de Comparacion
- Capital Semana Anterior, Var vs Semana Anterior, % Var vs Semana Anterior
- Comparacion capital, diferencia capital
- Comparacion cantidad, diferencia cantidad

## Columnas Calculadas

### Caida Primera/Segunda/Tercera Cuota (Base total)
Flag indicando si el credito cayo en cada cuota.

### Canal Cruce Objetivos (Base total)
Canal normalizado para cruce con objetivos.

### Canal Resumido2 / Canal_Region / Venta Argen (Base motor)
Agrupaciones de canales.

### Edad agrupada (BCD)
Rangos de edad.

## Relaciones
- Base total[CreditoId] -> Base motor[CreditoId] (Many to One)
- Base total[Fecha Liquidacion OK] -> Tabla_Fechas[Date] (Many to One)
- Base total[Canal Venta] -> GruposComerciales[CanalVenta] (Many to One)
- Base total[Canal Sin Finadi] -> Origen[Canal Sin Finadi] (Many to One)
- Base total[Canal Venta] -> Provincia canal[Canal] (Many to One)
- Tabla_Fechas[Inicio mes] -> Objetivos[Fecha] (Many to One)

## Filtros Disponibles
- Producto generico
- Fecha (Año/Mes/Dia)
- Camapaña, Plan, Estado
- Canañ_Region, Canal_Agrupado
- Estado motor, Canal motor
- Ejecutivo, Ejecutivo agrupado
- Provincia, Situacion Laboral, Actividad Laboral
- Edad agrupada, Medio de cobro
- GrupoComercial

## Notas
- El reporte tiene 6 paginas: resumen consumo, proyectado, productividad, consultas motor, analisis comercio, detalle demografico.
- Incluye analisis de consultas al motor SIISA con tasas de aprobacion/rechazo.
- La productividad mide creditos activados (SubEstadoId = 103) por ejecutivo.
- Los botones de arrepentimiento se excluyen de las ventas.
- Canal Consumo incluye ARGEN COMPRAS y FINADI COMPRAS.
