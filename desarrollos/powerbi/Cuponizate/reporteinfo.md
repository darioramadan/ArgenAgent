# Cuponizate

## Informacion General
- **Area usuaria:** Comercial / Fidelizacion
- **Proposito:** Seguimiento de ventas y cobranza de creditos con afiliacion Cuponizate
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Cuponizate
- **Fuente:** SQL Server - SmarterFinancial.dbo.Creditos + joins
- **Filtro:** Creditos que tienen PersonasAfiliaciones Y EstadoId = 10 (Liquidado)
- **Columnas principales:**
  - id_cuponizate (Id del credito)
  - Credito (Numero)
  - ImporteCuota
  - ResponsableIngreso
  - FechaLiquidacion
  - Sucursal, Canal, Producto, Plan
  - Cui
  - Sector (desde Usuarios_Sector)
  - EstadoId
  - Año Mes Operativo (calculada)

### Cobranza
- **Fuente:** SQL Server - SmarterFinancial.dbo.Foto_SubdiarioCobranzasMesActual
- **Proposito:** Pagos del mes actual para calcular eficiencia
- **Columnas principales:**
  - EmpresId, Sucursal, SucursalOrigen, SucursalCobro
  - PersonaCuil, PersonaDocumento, PersonaNombre
  - CreditoNumero, CreditoCanalVenta, CreditoEstado
  - Cuota, CuotaId, CuotaVencimiento, CuotaImporte
  - PagoCapital, PagoInteres, PagoCargos, PagoPunitorios, PagoCargosCobranza
  - PagoFecha, PagoFechaAplicacion, PagoCaja

## Medidas DAX

### Cantidad
Cantidad de creditos Cuponizate distintos.
```dax
DISTINCTCOUNT ( Cuponizate[id_cuponizate] )
```

### ImporteCuota
Suma del importe de cuota.
```dax
SUM ( Cuponizate[ImporteCuota] )
```

### Cobros
Suma total de cobranza (capital + interes + cargos + punitorios).
```dax
SUMX (
    Cobranza,
    Cobranza[PagoCapital] + Cobranza[PagoCargos] + Cobranza[PagoCargosCobranza]
    + Cobranza[PagoInteres] + Cobranza[PagoPunitorios]
)
```

### Eficiencia
Porcentaje de cobros sobre importe cuota.
```dax
DIVIDE ( [Cobros], [ImporteCuota], 0 )
```

## Columnas Calculadas

### Año Mes Operativo (Cuponizate)
Calcula el mes operativo: si dia >= 21, pertenece al mes siguiente.
```dax
IF(
    DAY( Cuponizate[FechaLiquidacion] ) >= 21,
    EOMONTH( Cuponizate[FechaLiquidacion], 0 ) + 1,
    DATE(
        YEAR( Cuponizate[FechaLiquidacion] ),
        MONTH( Cuponizate[FechaLiquidacion] ),
        1
    )
)
```

## Relaciones
- Cuponizate[Credito] -> Cobranza[CreditoNumero] (One to Many)

## Filtros Disponibles
- Sector
- Sucursal
- Canal
- Producto
- Plan
- Fecha Liquidacion (Año/Mes/Dia)

## Notas
- Cuponizate es el programa de afiliacion de la empresa.
- Solo se consideran creditos con EstadoId = 10 (Liquidados).
- El reporte tiene 2 paginas: resumen de ventas y eficiencia de cobranza.
- El ResponsableIngreso se convierte a mayusculas para match con Usuarios_Sector.
