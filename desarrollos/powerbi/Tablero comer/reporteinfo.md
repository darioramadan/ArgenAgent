# Tablero comer

## Informacion General
- **Area usuaria:** Comercializadores
- **Proposito:** Tablero de seguimiento diario de ventas de comercializadores vs objetivo mensual
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Base Ventas
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Filtro:** Estado = 'Activa' AND Fecha Liquidacion V.Consumo >= primer dia del mes actual
- **Columnas principales:**
  - Credito, Documento, Nombre
  - Capital (con reemplazos de valores especificos)
  - Canal Venta, Canal Sin Finadi
  - Fecha, Fecha Liquidacion V.Consumo
  - Año mes Operativo OK

### Objetivos
- **Fuente:** SharePoint (ComerObjetivos.xlsx)
- **Proposito:** Objetivos mensuales por comercializadora
- **Columnas:**
  - Comercializadora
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
- **Proposito:** Timestamp de ultima actualizacion

## Medidas DAX

### Capital
```dax
VAR _capital = SUM ( 'Base Ventas'[Capital] )
RETURN _capital
```

### Cantidad
```dax
VAR _cantidad = COUNTROWS ( 'Base Ventas' )
RETURN IF ( ISBLANK ( _cantidad ), 0, _cantidad )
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
Monto diario necesario para cumplir objetivo, basado en dias habiles restantes.

### Dias_hábiles_financiera
```dax
CALCULATE (
    COUNT ( 'Calendar'[Date] ),
    'Calendar'[Feriados] = "habil",
    'Calendar'[Dia] <> "domingo" && 'Calendar'[Dia] <> "sábado"
)
```

### Dias_hábiles_consumo
```dax
CALCULATE (
    COUNT ( 'Calendar'[Date] ),
    'Calendar'[Feriados] = "habil",
    'Calendar'[Dia] <> "domingo"
)
```

### Dias_venta_consumo_today
Dias habiles transcurridos hasta hoy.

### Dias_hábiles_consumo_today
Dias habiles del mes actual.

### % pendiente cap
Porcentaje pendiente sobre objetivo.

### Leyenda argenpesos
Texto dinamico que indica estado de cumplimiento.

## Columnas Calculadas

### Dia (Calendar)
Nombre del dia de la semana.

### Feriados (Calendar)
"habil" o nombre del feriado segun Dim Feriados.

### Dias transcurridos (Calendar)
Contador de dias transcurridos.

### Dias habiles sucursal (Calendar)
Dias habiles para sucursales (L-S).

## Relaciones
- Base Ventas[Canal Sin Finadi] -> Objetivos[Comercializadora] (Many to One)
- Calendar[Date] -> Dim Feriados[Fecha] (One to One)

## Filtros Disponibles
- Comercializadora
- Fecha Liquidacion V.Consumo (Dia)

## Notas
- Tablero simplificado para uso de comercializadores.
- Solo muestra creditos activos del mes en curso.
- Calcula automaticamente los dias habiles considerando feriados.
- Los objetivos se cargan desde Excel en SharePoint.
- Incluye reemplazos manuales de capital para casos especificos (errores de carga).
