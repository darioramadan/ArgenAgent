# Cupos

## Informacion General
- **Area usuaria:** Riesgo / Analisis de Credito
- **Proposito:** Seguimiento de productividad de analistas de riesgo, tasas de aprobacion/rechazo, y analisis de consultas al motor de scoring
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### LogEstados
- **Fuente:** SQL Server - BasesExternas.DataBi.Consultas_riesgo_last_year
- **Proposito:** Gestiones de cupos/creditos del ultimo año
- **Columnas principales:**
  - CreditoId, Documento
  - Fecha Gestion, Responsable, Sector
  - Descripcion (estado del cupo)
  - MotivoRechazo
  - Dia Nombre (calculada), Hora Gestion (ubicaciones) (calculada)

### BaseCompletaDiaria
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria
- **Proposito:** Datos de creditos para cruzar con gestiones
- **Columnas principales:**
  - CreditoId, Clave Unica, Documento, Nombre
  - Empresa, Capital, Producto, Plan, Credito, Legajo
  - Canal Venta, Origen Credito, Origen Operacion
  - Fecha Liquidacion, Estado
  - Y muchas mas columnas de detalle de credito

### Usuarios
- **Fuente:** SQL Server - SmarterFinancial.dbo.Usuarios + TiposSectorUsuario
- **Filtro:** Usuarios de sectores "Riesgo Comercializadores" o "Riesgo Sucursales"
- **Columnas:**
  - Nombre, Login
  - Sector (Riesgo Comercializadores / Riesgo Sucursales)
  - Nombre - Copia (normalizado)

### Estado
- **Fuente:** Tabla calculada DAX desde LogEstados[Descripcion]
- **Proposito:** Dimension de estados para filtros
- **Columnas:**
  - Descripcion
  - Descripcion 2 (normalizada: Cupo Aprobado, Cupo Modificado, Para Transferir, Rechazada, Verificaciones)

### ConsultasMotorView
- **Fuente:** SQL Server - BasesExternas.dbo.ConsultasMotorSiisaComerSucursal
- **Proposito:** Consultas al motor de scoring SIISA
- **Columnas principales:**
  - Fecha, Filtro Fecha
  - Cliente, Producto, Origen
  - pol_SucursalPredeterminada
  - resultado, Motivo (extraido de resultado)

### Calendario
- **Fuente:** Tabla calculada DAX desde ConsultasMotorView
- **Columnas:**
  - Date, Dia, Dia (#), Mes, Año

### dim_rechazos
- **Fuente:** Excel SharePoint (MOTIVOS DE RECHAZO RESUELTO.xlsx)
- **Proposito:** Normalizar motivos de rechazo
- **Columnas:**
  - Rechazo (original)
  - Rechazo normalizado

### Rechazos
- **Fuente:** Tabla calculada DAX
- **Proposito:** Selector de vista (total vs porcentaje)

## Medidas DAX

### Consultas Analizadas
Cantidad de gestiones.
```dax
COUNT ( LogEstados[CreditoId] )
```

### Consultas Analizadas 2
Cantidad de creditos unicos gestionados.
```dax
DISTINCTCOUNT ( LogEstados[CreditoId] )
```

### Cupo Aprobado
```dax
CALCULATE ( [Consultas Analizadas 2], Estado[Descripcion 2] = "Cupo Aprobado" )
```

### Cupo Modificado
```dax
CALCULATE ( [Consultas Analizadas 2], Estado[Descripcion 2] = "Cupo Modificado" )
```

### Para Transferir
```dax
CALCULATE ( [Consultas Analizadas 2], Estado[Descripcion 2] = "Para Transferir" )
```

### Rechazada
```dax
CALCULATE ( [Consultas Analizadas 2], Estado[Descripcion 2] = "Rechazada" )
```

### Verificaciones
```dax
CALCULATE ( [Consultas Analizadas 2], Estado[Descripcion 2] = "Verificaciones" )
```

### Total
```dax
[Cupo Aprobado] + [Cupo Modificado] + [Para Transferir] + [Rechazada] + [Verificaciones]
```

### Tasa aprobacion
```dax
CALCULATE ( COUNT ( LogEstados[CreditoId] ), Estado[Descripcion 2] = "Cupo Aprobado" )
    / COUNT ( LogEstados[CreditoId] )
```

### Tasa rechazado
```dax
CALCULATE ( COUNT ( LogEstados[CreditoId] ), Estado[Descripcion 2] = "Rechazada" )
    / COUNT ( LogEstados[CreditoId] )
```

### % Aprobacion
Porcentaje de aprobacion sobre total.

### % Verificaciones
Porcentaje de verificaciones sobre total.

### ConsultasRechazadas (Medidas motor)
Cantidad de consultas rechazadas por el motor de scoring.

### CrecimientoRechazos (Medidas motor)
Variacion de rechazos respecto a periodo anterior.

## Relaciones
- LogEstados[Responsable] -> Usuarios[Login] (Many to One)
- LogEstados[CreditoId] -> BaseCompletaDiaria[CreditoId] (Many to One)
- LogEstados[Descripcion] -> Estado[Descripcion] (Many to One)
- ConsultasMotorView[Motivo] -> dim_rechazos[Rechazo] (Many to One)
- ConsultasMotorView[Fecha] -> Calendario[Date] (Many to One)

## Filtros Disponibles
- Sector (Riesgo Comercializadores, Riesgo Sucursales)
- Usuario / Nombre
- Fecha Gestion (Año/Mes/Dia)
- Canal Venta, Origen Credito, Origen Operacion
- Rechazo normalizado
- Cliente, Producto, Origen (para motor)

## Notas
- El reporte tiene 8 paginas: productividad analistas, rechazos motor, detalle gestiones, tasas por origen, etc.
- Los estados se normalizan a 5 categorias: Cupo Aprobado, Cupo Modificado, Para Transferir, Rechazada, Verificaciones.
- Las consultas al motor SIISA se analizan por separado para entender rechazos automaticos.
- Los usuarios se filtran solo a sectores de Riesgo.
