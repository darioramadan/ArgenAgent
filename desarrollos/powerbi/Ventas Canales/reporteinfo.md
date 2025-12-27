# Ventas Canales

## Informacion General
- **Area usuaria:** Comercial / Analisis
- **Proposito:** Analisis de ventas por canal, vendedor, producto, banco y segmentacion demografica
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Base Completa Diaria
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Filtro:** Estado NOT LIKE '%Aprobad%' AND Fecha Liquidacion >= 2022-01-01
- **Columnas principales:**
  - Credito, Documento, Nombre, Capital
  - Producto, Plan, Origen Credito, Canal Venta, Canal Sin Finadi
  - Vector Mora, Vector Mora Reducido, Vector Pago, Vector Pago OK
  - Saldo Capital, Total Ctas., Caida
  - Fecha Liquidacion, Fecha, Año mes Operativo OK
  - Provincia, Provincia Pais, Categoria, Tipo Cliente
  - Actividad Laboral, Situacion Laboral
  - periodo liquidacion (calculada), Tipo de comercio (calculada)

### Medidas
- **Fuente:** Tabla vacia para medidas
- **Proposito:** Contenedor de medidas DAX

### Vendedores
- **Fuente:** SQL Server - SmarterFinancial.dbo.Creditos
- **Proposito:** Vendedor por credito
- **Columnas:**
  - CreditoId
  - Vendedor (ResponsableIngreso en minusculas)

### Dim_CantComercios
- **Fuente:** SQL Server - SmarterFinancial
- **Proposito:** Cantidad de comercios por grupo comercial

### Dim_GrupoComercios
- **Fuente:** SQL Server - SmarterFinancial
- **Proposito:** Grupos comerciales y sus comercios

## Medidas DAX

### Capital Colocado
```dax
SUM ( 'Base Completa Diaria'[Capital] )
```

### Cantidad
```dax
COUNT ( 'Base Completa Diaria'[Credito] )
```

### Credito Promedio
```dax
[Capital Colocado] / [Cantidad]
```

### Prom Cuotas
```dax
AVERAGE ( 'Base Completa Diaria'[Total Ctas.] )
```

### %Vm
Porcentaje de saldo con VM > 2.
```dax
DIVIDE (
    CALCULATE (
        SUM ( 'Base Completa Diaria'[Saldo Capital] ),
        'Base Completa Diaria'[Vector Mora Reducido] > 2
    ),
    SUM ( 'Base Completa Diaria'[Capital] ),
    0
)
```

### %Vp
Porcentaje de saldo con VP > 2.
```dax
DIVIDE (
    CALCULATE (
        SUM ( 'Base Completa Diaria'[Saldo Capital] ),
        'Base Completa Diaria'[Vector Pago OK] > 2
    ),
    SUM ( 'Base Completa Diaria'[Capital] ),
    0
)
```

### %Caida
Porcentaje de capital caido en 1er cuota.
```dax
DIVIDE (
    CALCULATE (
        SUM ( 'Base Completa Diaria'[Capital] ),
        CONTAINSSTRING ( 'Base Completa Diaria'[Caida], "1ER" )
    ),
    SUM ( 'Base Completa Diaria'[Capital] ),
    0
)
```

### %Caida2
Porcentaje de capital caido en 2da cuota.
```dax
DIVIDE (
    CALCULATE (
        SUM ( 'Base Completa Diaria'[Capital] ),
        CONTAINSSTRING ( 'Base Completa Diaria'[Caida], "2DA" )
    ),
    SUM ( 'Base Completa Diaria'[Capital] ),
    0
)
```

## Columnas Calculadas

### periodo liquidacion (Base Completa Diaria)
Periodo año-mes de liquidacion.

### Tipo de comercio (Base Completa Diaria)
Clasificacion de tipo de comercio.

## Relaciones
- Base Completa Diaria[CreditoId] -> Vendedores[CreditoId] (Many to One)

## Filtros Disponibles
- Canal Venta, Canal Sin Finadi
- Vendedor
- Producto
- Banco Original
- Actividad Laboral, Situacion Laboral
- Origen Credito, Tipo de comercio
- Fecha Liquidacion (Año/Mes/Dia)
- Provincia, Categoria, Tipo Cliente, Plan

## Notas
- El reporte tiene 6 paginas: resumen por vendedor, detalle por canal, evolucion mensual, distribucion geografica, analisis VM/VP.
- Incluye metricas de riesgo (%VM, %VP, %Caida) por canal.
- Los vendedores se obtienen de SmarterFinancial.dbo.Creditos (ResponsableIngreso).
- El filtro excluye creditos en estado "Aprobado" (pendientes de liquidar).
