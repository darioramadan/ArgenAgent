# Informe Atencion al cliente Post Venta

## Informacion General
- **Area usuaria:** Atencion al Cliente
- **Proposito:** Seguimiento de gestiones post-venta, productividad de agentes, contactabilidad e intensidad de gestion
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### GestionesSmarter
- **Fuente:** SQL Server - BasesExternas.DataBi.vw_Gestiones_Atencion_Cliente + join con Tareas
- **Proposito:** Gestiones de atencion al cliente registradas en Smarter
- **Columnas principales:**
  - GestionId, PersonaId
  - Fecha
  - Responsable, Tarea, Respuesta
  - TipoGestion, Canal
  - sub_sector
  - Contacto (SI/NO, desde join con Tareas)
  - hora_gestion (calculada)

### Anura (referenciada en medidas)
- **Fuente:** Datos de telefonia Anura
- **Proposito:** Registro de llamadas telefonicas
- **Columnas referenciadas:**
  - IdAnura, Direccion 2 (Entrante/Saliente)
  - Estado 2 (Contestado)
  - DuracionConversacionSeg

## Medidas DAX

### Cantidad de gestiones
Cantidad de gestiones unicas.
```dax
DISTINCTCOUNT ( GestionesSmarter[GestionId] )
```

### Clientes gestionados
Cantidad de clientes unicos gestionados.
```dax
DISTINCTCOUNT ( 'GestionesSmarter'[PersonaId] )
```

### Intensidad
Promedio de gestiones por cliente.
```dax
[Cantidad de gestiones] / [Clientes gestionados]
```

### Contactacion
Porcentaje de gestiones con contacto efectivo.
```dax
CALCULATE (
    [Cantidad de gestiones],
    'GestionesSmarter'[Contacto] = "SI"
) / [Cantidad de gestiones]
```

### Sin contacto
Porcentaje sin contacto efectivo.
```dax
1 - [Contactacion]
```

### Llamadas totales new
Gestiones que son llamadas (Tarea contiene "llamad").
```dax
CALCULATE (
    [Cantidad de gestiones],
    CONTAINSSTRING ( GestionesSmarter[Tarea], "llamad" )
)
```

### Llamados entrantes (Anura)
```dax
CALCULATE ( COUNT ( Anura[IdAnura] ), Anura[Direccion 2] = "Entrante" )
```

### Llamados salientes (Anura)
```dax
CALCULATE ( COUNT ( Anura[IdAnura] ), Anura[Direccion 2] = "Saliente" )
```

### Llamados contestados (Anura)
Porcentaje de llamados contestados.
```dax
VAR Contestados =
    CALCULATE ( COUNT ( Anura[IdAnura] ), Anura[Estado 2] = "Contestado" )
        / COUNT ( Anura[IdAnura] )
RETURN IF ( Contestados > 1, 0, Contestados )
```

### SS Prom Llamado (Anura)
Duracion promedio de llamada en segundos.
```dax
AVERAGE ( Anura[DuracionConversacionSeg] )
```

### Abandonado
Tasa de abandono.

## Columnas Calculadas

### hora_gestion (GestionesSmarter)
Hora de la gestion.
```dax
HOUR( GestionesSmarter[Fecha] )
```

## Filtros Disponibles
- Responsable
- Canal
- sub_sector
- Tarea
- Contacto (SI/NO)
- Fecha (Año/Trimestre/Mes/Dia)

## Notas
- El reporte tiene 3 paginas: resumen general, detalle por hora/responsable, y detalle individual.
- El campo Contacto viene de un join con tabla Tareas que define cuales tareas/respuestas cuentan como contacto.
- Las medidas de Anura corresponden a la central telefonica (llamadas entrantes/salientes).
- La tabla Gestiones Smarter tambien se usa como filtro de responsable.
