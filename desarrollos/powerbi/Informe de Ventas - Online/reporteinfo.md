# Informe de Ventas - Online

## Informacion General
- **Area usuaria:** Canal Online
- **Proposito:** Seguimiento de ventas del canal online, cumplimiento de objetivos, productividad de agentes y analisis por categoria de cliente
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Base total
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Filtro:** Origen Credito = 'ONLINE' y Fecha Liquidacion > 2023-01-01
- **Columnas principales:**
  - Credito, Capital, Interes
  - Producto, Plan, Banco
  - Situacion Laboral, Categoria, Tipo Legajo, Tipo Cliente
  - Provincia, Empleador
  - Fecha Liquidacion, Fecha, Total Ctas., Edad
  - Edad Agrupada (calculada)

### Objetivo
- **Fuente:** Excel SharePoint (Objetivo mensual Online.xlsx)
- **Columnas:**
  - Fecha (date)
  - Objetivo mes Online (int)

### Gestiones
- **Fuente:** SQL Server - BasesExternas.DataBi.Gestiones_Smarter
- **Filtro:** Sector = 'Online', sin tareas migradas, ultimo año
- **Columnas principales:**
  - Login, Tarea, FechaGestion
  - Cantidad gestiones (calculada), Clientes (calculada)
  - Gestiones promedio (calculada), % S/T (calculada)
  - Horas (calculada)

### Tabla_Fechas
- **Fuente:** Tabla calculada DAX CALENDAR desde Base total
- **Columnas:**
  - Date, año-mes, inicio-mes

## Medidas DAX

### Cantidad
```dax
COUNT ( 'Base total'[Credito] )
```

### Capital Colocado
```dax
SUM ( 'Base total'[Capital] )
```

### Objetivo
```dax
SUM ( Objetivo[Objetivo mes Online] )
```

### % Cumplimiento
```dax
[Capital Colocado] / [Objetivo]
```

### $ Promedio
Promedio de capital por credito.

### Cuotas Prom
```dax
AVERAGE ( 'Base total'[Total Ctas.] )
```

### Intereses Generados
```dax
SUM ( 'Base total'[Interes] )
```

### Medidas por Categoria
- Oro(Q), Platino(Q), Plata(Q), Nuevo(Q): cantidad por categoria
- Capital_Oro, Capital_Platino, Capital_Plata, Capital_Nuevo: capital por categoria
- % Capital_Oro, % Capital_Platino, etc.: porcentaje de capital por categoria
- %Oro, %Platino, %Plata, %Nuevo: porcentaje de cantidad
- OroOccurrences, PlatinoOccurrences, etc.

### Gestiones
- Cantidad gestiones = DISTINCTCOUNT
- Clientes = clientes unicos
- Gestiones promedio = promedio por cliente
- % S/T = porcentaje sobre total

## Columnas Calculadas

### Edad Agrupada (Base total)
Agrupa edades en rangos: 18-19, 20-29, 30-39, etc.

## Relaciones
- Base total[Fecha Liquidacion] -> Tabla_Fechas[Date] (Many to One)
- Tabla_Fechas[inicio-mes] -> Objetivo[Fecha] (Many to One)
- Gestiones[FechaGestion] -> Tabla_Fechas[Date] (Many to One)

## Filtros Disponibles
- año-mes
- Producto, Plan, Banco
- Situacion Laboral, Categoria, Tipo Legajo, Tipo Cliente
- Provincia, Empleador
- Edad Agrupada
- Login (agente), Tarea

## Notas
- El reporte tiene 5 paginas: productividad gestiones, ventas resumen, ventas detalle, analisis demografico, y analisis por categoria/provincia.
- Las provincias se normalizan con tildes (CORDOBA -> CÓRDOBA).
- El objetivo es mensual por butaca, con valor fijo de referencia de $1.500.000.
- Se pueden analizar variaciones vs semana anterior.
