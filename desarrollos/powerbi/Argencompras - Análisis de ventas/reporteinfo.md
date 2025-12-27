# Argencompras - Análisis de ventas

## Informacion General
- **Area usuaria:** Consumo-Comercio
- **Proposito:** Seguimiento diario de ventas de Argencompras
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Venta
- **Fuente:** Excel SharePoint (VENTA CELULARES NOVIEMBRE 2.xlsx)
- **Columnas:**
  - FECHA (date)
  - ORIGEN (text)
  - CANAL VENTA (text)
  - PRODUCTO (text)
  - IMEI (int)
  - MONTO REAL (number)
  - MEDIOS DE COBRO (text)
  - TipoProducto (text)

### Objetivo
- **Fuente:** Excel SharePoint (Objetivos.xlsx)
- **Columnas:**
  - Sucursal (text)
  - Objetivo (int)

## Medidas DAX

### Real argenCompras
Cuenta unidades vendidas. Para telefonos usa IMEI distintos, para otros productos cuenta filas.
```dax
VAR _imei =
    CALCULATE (
        DISTINCTCOUNT ( Venta[IMEI] ),
        NOT ISBLANK ( Venta[IMEI] )
    )
        + CALCULATE (
            COUNTROWS ( Venta ),
            ISBLANK ( Venta[IMEI] )
        )
VAR _tipo =
    CALCULATE (
        DISTINCTCOUNT ( Venta[IMEI] ),
        Venta[TipoProducto] = "TELÉFONO"
    )
        + CALCULATE (
            COUNTROWS ( Venta ),
            Venta[TipoProducto] <> "TELÉFONO"
        )
RETURN
    IF (
        ISFILTERED ( Venta[TipoProducto] ),
        _imei,
        _tipo
    )
```

### Ticket Prom
Ticket promedio = Monto total / Cantidad de unidades.
```dax
VAR Total =
    SUM ( Venta[MONTO REAL] )
RETURN
    DIVIDE (
        Total,
        [Real argenCompras],
        0
    )
```

## Relaciones
- Venta[FECHA] -> LocalDateTable[Date] (Many to One)
- Venta[CANAL VENTA] -> Objetivo[Sucursal] (Many to One)

## Filtros Disponibles
- Canal Venta
- Medios de Cobro
- TipoProducto
- Fecha (Year/Month/Day)

## Notas
Ninguna particularidad especial.
