# Tablero sucursales

## Informacion General
- **Area usuaria:** Sucursales
- **Proposito:** Tablero de seguimiento diario de ventas de sucursales vs objetivo mensual
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Base Ventas
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Filtro:** Estado = 'Activa' AND Fecha Liquidacion V.Consumo >= primer dia del mes actual
- **Columnas principales:**
  - Credito, Documento, Nombre
  - Capital
  - Canal Venta, Canal Sin Finadi
  - Fecha, Fecha Liquidacion V.Consumo
  - Año mes Operativo OK

### Objetivos
- **Fuente:** Excel SharePoint (SucuObjetivos.xlsx)
- **Proposito:** Objetivos mensuales por sucursal
- **Columnas:**
  - Sucursal
  - Objetivo (monto)

### Calendar
- **Fuente:** Tabla calculada DAX desde Dim Feriados
- **Columnas:**
  - Date, Dia, Feriados
  - Today(), Dias transcurridos, Dias habiles sucursal

### Dim Feriados
- **Fuente:** Excel SharePoint (FeriadosDim.xlsx)
- **Columnas:**
  - Fecha, motivo, tipo

### Ultima actualizacion
- **Fuente:** DateTime.LocalNow()

## Medidas DAX

### Capital
```dax
SUM ( 'Base Ventas'[Capital] )
```

### Cantidad
```dax
COUNTROWS ( 'Base Ventas' )
```

### Objetivo
```dax
SUM ( Objetivos[Objetivo] )
```

### Real/Objetivo
```dax
[Capital] / [Objetivo]
```

### Pendiente
```dax
IF ( [Real/Objetivo] >= 1, 0, [Objetivo] - [Capital] )
```

### Deberia vender sucursales
Monto diario necesario para cumplir objetivo.

### Dias_hábiles_sucursal
Dias habiles del mes (L-S, excluye feriados).

### Dias_venta_sucursal_today
Dias habiles transcurridos hasta hoy.

### % pendiente cap
Porcentaje pendiente sobre objetivo.

### Leyenda argenpesos
Texto dinamico de estado de cumplimiento.

## Columnas Calculadas

### Dia (Calendar)
Nombre del dia de la semana.

### Feriados (Calendar)
"habil" o nombre del feriado.

### Dias habiles sucursal (Calendar)
Dias habiles para sucursales (L-S).

## Relaciones
- Base Ventas[Canal Sin Finadi] -> Objetivos[Sucursal] (Many to One)
- Calendar[Date] -> Dim Feriados[Fecha] (One to One)

## Filtros Disponibles
- Sucursal
- Fecha Liquidacion V.Consumo (Dia)

## Notas
- Tablero simplificado para uso de sucursales.
- Solo muestra creditos activos del mes en curso.
- Calcula automaticamente los dias habiles considerando feriados.
- Sucursales trabajan L-S (diferente a financiera que trabaja L-V).
