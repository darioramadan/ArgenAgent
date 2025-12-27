# Gestiones - Encuestas de Calidad

## Informacion General
- **Area usuaria:** Calidad / Atencion al Cliente
- **Proposito:** Seguimiento de encuestas de calidad post-gestion, midiendo contactabilidad, conformidad y adopcion de app
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### fact
- **Fuente:** SQL Server - BasesExternas.dbo.Canal_Calidad
- **Proposito:** Encuestas de calidad realizadas a clientes
- **Columnas principales:**
  - Fecha, Responsable, TipoGestion, TipoRespuesta
  - Canal
  - LeyoContrato, ConfirmaMonto, Recomendaria, ProponeCambios
  - ConoceAPP, ResultadoAtencion, FormaLlegada, ManejoRedes
  - EncontroInformacion, FueProceso
  - DemoraCompletarSol, DemoraRespuestaSol
  - ExperienciaApp
  - Periodo (calculada), Periodo (orden) (calculada), Dia de gestion (calculada)

## Medidas DAX

### Gestiones
Total de gestiones/encuestas realizadas.
```dax
COUNTROWS ( 'fact' )
```

### Contactos
Gestiones donde se logro contactar al cliente.
```dax
CALCULATE ( [Gestiones], 'fact'[TipoRespuesta] = "CONTACTADO" )
```

### Contactabilidad
Porcentaje de contactabilidad.
```dax
DIVIDE ( [Contactos], [Gestiones] )
```

### Conformidad
Porcentaje de clientes conformes sobre contactados.
```dax
DIVIDE (
    CALCULATE ( [Contactos], 'fact'[ResultadoAtencion] = "CONFORME" ),
    [Contactos]
)
```

### Confirma monto
Porcentaje que confirma el monto del credito.
```dax
DIVIDE (
    CALCULATE ( [Contactos], 'fact'[ConfirmaMonto] = "SI" ),
    [Contactos]
)
```

### LeyoContrato
Porcentaje que leyo el contrato.
```dax
DIVIDE (
    CALCULATE ( [Contactos], 'fact'[LeyoContrato] = "SI" ),
    [Contactos]
)
```

### Recomendaria
Porcentaje que recomendaria la empresa.
```dax
DIVIDE (
    CALCULATE ( [Contactos], 'fact'[Recomendaria] = "SI" ),
    [Contactos]
)
```

### Conoce app
Porcentaje que conoce la app.
```dax
DIVIDE (
    CALCULATE ( [Contactos], 'fact'[ConoceAPP] = "SI" ),
    [Contactos]
)
```

### # Conoce App
Cantidad que conoce la app.
```dax
CALCULATE ( [Contactos], 'fact'[ConoceAPP] = "SI" )
```

## Columnas Calculadas

### Periodo (fact)
```dax
FORMAT( 'fact'[Fecha], "yyyy-mm" )
```

### Periodo (orden) (fact)
```dax
DATE( YEAR( 'fact'[Fecha] ), MONTH( 'fact'[Fecha] ), 1 )
```

### Dia de gestion (fact)
Nombre del dia de la semana.

## Filtros Disponibles
- Canal
- Responsable
- Periodo (Año-Mes)
- Dia de gestion
- Fecha (Año/Mes/Dia)
- EncontroInformacion, FueProceso
- DemoraCompletarSol, DemoraRespuestaSol
- ExperienciaApp

## Notas
- El reporte tiene 3 paginas: resumen de indicadores, detalle por canal, y detalle individual.
- Solo se consideran "Contactos" las gestiones con TipoRespuesta = "CONTACTADO".
- Los indicadores de calidad (Conformidad, LeyoContrato, etc.) se calculan sobre contactos efectivos.
- La tabla Canal_Calidad tambien se expone en otra hoja como detalle editable.
