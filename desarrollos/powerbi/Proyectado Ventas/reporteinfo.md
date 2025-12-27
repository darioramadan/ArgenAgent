# Proyectado Ventas

## Informacion General
- **Area usuaria:** Comercial / Finanzas
- **Proposito:** Seguimiento de ventas vs objetivos, proyecciones de cumplimiento mensual por canal y sucursal
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Base Ventas
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Filtro:** Fecha Liquidacion V.Consumo >= 2024-10-01, excluye botones de arrepentimiento
- **Columnas principales:**
  - Credito, Documento, Nombre, Empresa
  - Capital, Producto, Producto generico, Plan
  - Canal Venta, Canal Sin Finadi, Canal Proyectados
  - Fecha Liquidacion, Fecha Liquidacion OK, Fecha Liquidacion V.Consumo
  - Proyectado, Canal Cruce Objetivos (calculadas)
  - Tipo Cliente Proyectado, Banco Original OK

### Objetivos
- **Fuente:** Excel SharePoint (Objetivos.xlsx)
- **Proposito:** Objetivos mensuales por sucursal
- **Columnas:**
  - Sucursal
  - Objetivo (monto)
  - Canal Proyectado

### Objetivos Argencompras
- **Fuente:** Excel SharePoint (Objetivos.xlsx - Hoja2)
- **Proposito:** Objetivos para canal Argencompras
- **Columnas:**
  - Sucursal
  - Objetivo
  - Capital promedio argencompras

### Venta Celulares
- **Fuente:** Excel SharePoint (VENTA CELULARES.xlsx)
- **Proposito:** Ventas de celulares por canal consumo
- **Columnas:**
  - FECHA, ORIGEN, CANAL VENTA
  - PRODUCTO, TipoProducto, IMEI
  - MONTO REAL, MEDIOS DE COBRO
  - Vendedor

### Calendar
- **Fuente:** Tabla calculada DAX desde Dim Feriados
- **Columnas:**
  - Date, Month_year, Today()
  - Dia, Feriados (habil/feriado)

### Dim Feriados
- **Fuente:** Excel SharePoint (FeriadosDim.xlsx)
- **Columnas:**
  - Fecha, motivo, tipo

### Botones
- **Fuente:** SQL Server - SmarterFinancial.dbo.NotasCredito
- **Proposito:** Excluir creditos con boton de arrepentimiento

### Ultima actualizacion
- **Fuente:** DateTime.LocalNow()
- **Proposito:** Timestamp de ultima actualizacion

## Medidas DAX

### Capital
```dax
SUM ( 'Base Ventas'[Capital] )
```

### Cantidad de Creditos
```dax
COUNTROWS ( 'Base Ventas' )
```

### Promedio Capital
```dax
AVERAGE ( 'Base Ventas'[Capital] )
```

### Objetivo
```dax
SUM ( Objetivos[Objetivo] )
```

### Objetivo Cantidad
Cantidad objetivo de creditos.

### Real/Objetivo
```dax
[Capital] / [Objetivo]
```

### Real/Objetivo Cantidad
Porcentaje de cumplimiento en cantidad.

### Proyectado
Capital proyectado a fin de mes.

### Proyectado/Objetivo
Porcentaje de cumplimiento proyectado.

### Pendiente
```dax
IF ( [Real/Objetivo] >= 1, 0, [Objetivo] - [Capital] )
```

### Deberia vender
Venta diaria necesaria para cumplir objetivo.

### Cumpliría
Indicador de si cumplira objetivo con ritmo actual.

### Dias_hábiles_financieraA / Dias_hábiles_consumo
Dias habiles del mes (excluye feriados y fines de semana).

### Dias_hábiles_financiera_today / Dias_hábiles_consumo_today
Dias habiles transcurridos hasta hoy.

### Medidas ArgenCompras
- Capital Argencompras, Cantidad argenCompras
- Objetivo Argencompras, Proyectado Argencompras
- Pendiente argencompras, Deberia vender argencompras
- Venta por canales ArgenCompras

## Columnas Calculadas

### Canal Cruce Objetivos (Base Ventas)
Canal normalizado para cruce con tabla Objetivos.

### Proyectado (Base Ventas)
Flag para proyecciones.

### Month_year (Calendar)
Periodo año-mes para filtros.

## Relaciones
- Base Ventas[Fecha Liquidacion OK] -> Calendar[Date] (Many to One)
- Base Ventas[Canal Cruce Objetivos] -> Objetivos[Sucursal] (Many to One)
- Venta Celulares[FECHA] -> Calendar[Date] (Many to One)
- Venta Celulares[CANAL VENTA] -> Objetivos Argencompras[Sucursal] (Many to One)
- Dim Feriados[Fecha] <-> Calendar[Date] (One to One, bidireccional)

## Filtros Disponibles
- Month_year (periodo)
- Canal Proyectado, Sucursal
- Producto
- Empresa
- Banco Original OK
- Canal Sin Finadi
- TipoProducto, Vendedor (ArgenCompras)

## Notas
- El reporte tiene 10 paginas: resumen general, ArgenCompras, cantidad, sucursales, empresas, tipo cliente, cumplimiento, ArgenCompras productos, diagnostico, vendedores.
- Proyecta ventas a fin de mes basandose en ritmo actual y dias habiles restantes.
- Los botones de arrepentimiento se excluyen mediante join con tabla Botones.
- Maneja dos lineas de producto: Financiera (L-V) y Consumo (L-S).
