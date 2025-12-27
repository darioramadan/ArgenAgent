# Cuadros Ventas

## Informacion General
- **Area usuaria:** Comercial / Ventas
- **Proposito:** Seguimiento de ventas vs objetivos por sucursal y canal, con vista de cumplimiento en cantidad y capital
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Base Ventas
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Filtro:** Fecha Liquidacion V.Consumo del año actual, excluyendo botones de arrepentimiento
- **Columnas principales:**
  - Fecha, Empresa, Nombre, Documento
  - Credito, Legajo, ID, Clave Unica
  - Producto generico, Producto, Plan
  - Capital, Interes, Cargos, Monto total
  - Cobranza, % Cobranzas, Saldo Capital
  - Canal Venta, Canal Sin Finadi, Origen Credito
  - Fecha Liquidacion, Fecha Liquidacion V.Consumo, Fecha Alta
  - Estado, Vector Mora, Vector Pago
  - Canal Cruce Objetivos (calculada)

### Objetivos
- **Fuente:** Excel SharePoint (Objetivos historicos.xlsx)
- **Proposito:** Objetivos de venta por sucursal, canal y mes
- **Columnas:**
  - Fecha del Objetivo (date)
  - Canal Proyectado (text)
  - Sucursal (text)
  - Objetivo (currency) - monto objetivo
  - Cantidad (int) - cantidad objetivo

### Venta Celulares
- **Fuente:** Excel SharePoint (VENTA CELULARES NOVIEMBRE 2.xlsx)
- **Proposito:** Ventas de Argencompras (celulares y otros productos)
- **Filtro:** Año actual
- **Columnas:**
  - FECHA, ORIGEN, CANAL VENTA, PRODUCTO
  - IMEI, MONTO REAL, MEDIOS DE COBRO
  - TipoProducto, Vendedor

### Objetivos Argencompras
- **Fuente:** Excel SharePoint (Objetivos.xlsx - Hoja2)
- **Proposito:** Objetivos especificos para Argencompras
- **Columnas:**
  - Sucursal (text)
  - Objetivo (int)

### Botones
- **Fuente:** SQL Server - SmarterFinancial.dbo.NotasCredito + joins
- **Proposito:** Identificar creditos con boton de arrepentimiento para excluirlos de ventas
- **Filtro:** EsBotonDeArrepentimiento = 1
- **Columnas:**
  - Id, TransaccionId, Fecha, FechaAlta, Importe
  - PersonaId, Letra, PuntoVenta, Numero
  - credito (numero de credito para match)

### Calendar
- **Fuente:** Tabla calculada DAX desde Dim Feriados
- **Proposito:** Dimension de fechas para filtros
- **Columnas:**
  - Date
  - Month_year (calculada)
  - Today() (calculada)

### Dim Feriados
- **Fuente:** Excel SharePoint (FeriadosDim.xlsx)
- **Columnas:**
  - Fecha, motivo, tipo

### dim_canalventa_consumo_sucu
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria
- **Proposito:** Dimension de canales de venta de consumo (Argen/Finadi Compras)
- **Filtro:** CanalVenta LIKE '%ARGEN COMPRAS%' OR '%FINADI COMPRAS%'

### Parametro ventas ArgenPesos
- **Fuente:** Tabla calculada DAX
- **Proposito:** Selector para alternar entre vista por Cantidad o por Capital

### Canal cruce objetivos
- **Fuente:** Tabla calculada DAX
- **Proposito:** Union de canales de Base Ventas y Objetivos para cruce

## Medidas DAX

### Capital
Suma de capital vendido.
```dax
CALCULATE ( SUM ( 'Base Ventas'[Capital] ) )
```

### Cantidad
Cantidad de operaciones vendidas.
```dax
COUNTROWS ( 'Base Ventas' )
```

### Objetivo $
Suma del objetivo en monto.
```dax
SUM ( Objetivos[Objetivo] )
```

### Objetivo #
Suma del objetivo en cantidad.
```dax
SUM ( Objetivos[Cantidad] )
```

### Cumplimiento $
Porcentaje de cumplimiento en monto.
```dax
DIVIDE ( [Capital], [Objetivo $], 0 )
```

### Cumplimiento #
Porcentaje de cumplimiento en cantidad.
```dax
DIVIDE ( [Cantidad], [Objetivo #], 0 )
```

### Real argenCompras
Cantidad real de ventas Argencompras. Para telefonos usa IMEI distintos, para otros cuenta filas.
```dax
CALCULATE (
    DISTINCTCOUNT ( 'Venta Celulares'[IMEI] ),
    'Venta Celulares'[TipoProducto] = "TELEFONO"
)
    + CALCULATE (
        COUNTROWS ( 'Venta Celulares' ),
        'Venta Celulares'[TipoProducto] <> "TELEFONO"
    )
```

### Cantidad argenCompras
Cantidad para Argencompras (referenciada en visuales).

## Relaciones
- Base Ventas[Fecha Liquidacion V.Consumo] -> Calendar[Date] (Many to One)
- Base Ventas[Canal Cruce Objetivos] -> Objetivos[Sucursal] (Many to One)
- Venta Celulares[CANAL VENTA] -> Objetivos Argencompras[Sucursal] (Many to One)
- Venta Celulares[FECHA] -> Calendar[Date] (Many to One)
- Base Ventas[Credito] -> Botones[credito] (Many to One, para excluir)

## Filtros Disponibles
- Empresa (ArgenPesos, Finadi)
- Canal Proyectado
- Sucursal
- Month_year (Mes/Año)
- Parametro ventas ArgenPesos (Ver en Cantidad / Ver por Capital)
- Medios de Cobro (para Argencompras)

## Notas
- El reporte tiene 3 paginas: resumen general, detalle ArgenPesos, y detalle Argencompras.
- Se excluyen los creditos con boton de arrepentimiento (10 dias habiles para devolver).
- SAN MIGUEL y SAN MIGUEL2 se normalizan a "SAN MIGUEL 2".
- Para Argencompras, los telefonos se cuentan por IMEI unico, otros productos por fila.
