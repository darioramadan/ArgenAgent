# Cobranza primera cuota

## Informacion General
- **Area usuaria:** Auditoria y Cobranzas
- **Proposito:** Medir eficiencia de cobro de primera cuota e identificar morosos tempranos
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### PrimeraCuota
- **Fuente:** SQL Server - SmarterFinancial.dbo.SituacionesInicioMes + BasesExternas.dbo.BaseTotal
- **Filtro:** PrimerCuotaImpaga = 1
- **Columnas principales:**
  - PersonaId, PersonaNombre, PersonaDocumento, PersonaCui
  - CreditoId, CreditoNumero, Credito
  - VectorMora, VectorPago
  - SaldoTotal, SaldoVencido
  - Canal Venta, Canal Sin Finadi, Origen Credito, Producto
  - Situacion Laboral, Actividad Laboral
  - Telefono, Dia cobro
  - PrimerVencimientoImpago, UltimoPago

### Subdiario
- **Fuente:** SQL Server - SmarterFinancial.dbo.Foto_SubdiarioCobranzasMesActual
- **Filtro:** Cuota = 1 (solo primera cuota)
- **Columnas principales:**
  - Sucursal, SucursalOrigen, SucursalCobro
  - PersonaCuil, PersonaDocumento, PersonaNombre
  - CreditoNumero, CreditoCanalVenta, CreditoEstado
  - PagoCapital, PagoInteres, PagoCargos, PagoPunitorios, PagoCargosCobranza
  - PagoFecha, PagoFechaAplicacion
  - CobranzaTotal (columna calculada)

### Parametro
- **Proposito:** Selector para alternar entre vista porcentual (%) y monetaria ($)

## Medidas DAX

### Deuda
```dax
SUM ( PrimeraCuota[SaldoVencido] )
```

### Pagos
```dax
SUM ( Subdiario[CobranzaTotal] )
```

### Eficiencia Primera Cuota
Porcentaje de cobranza sobre deuda.
```dax
DIVIDE (
    [Pagos],
    [Deuda],
    0
)
```

### Cantidad de clientes
```dax
DISTINCTCOUNT ( PrimeraCuota[PersonaCui] )
```

### Cantidad de creditos
```dax
DISTINCTCOUNT ( PrimeraCuota[CreditoId] )
```

### Cantidad de creditos cobrados
```dax
DISTINCTCOUNT ( Subdiario[CreditoNumero] )
```

### Eficiencia creditos
Porcentaje de creditos cobrados sobre total.
```dax
DIVIDE (
    [Cantidad de creditos cobrados],
    [Cantidad de creditos],
    0
)
```

## Columnas Calculadas

### CobranzaTotal (Subdiario)
```dax
Subdiario[PagoCapital] + Subdiario[PagoCargos] + Subdiario[PagoCargosCobranza] + Subdiario[PagoInteres]
```

### Incluir (PrimeraCuota)
Indica si el primer vencimiento es del mes actual.
```dax
IF( FORMAT(PrimeraCuota[PrimerVencimientoImpago], "mm-yyyy" ) = FORMAT( TODAY(), "mm-yyyy" ), TRUE(), FALSE() )
```

## Relaciones
- Subdiario[ClaveUnica] -> PrimeraCuota[ClaveUnica] (Many to One)
- ClaveUnica = CONCAT(Cuil, Credito)

## Filtros Disponibles
- Situacion Laboral
- Actividad Laboral
- Origen Credito
- Producto
- Canal Venta
- Situacion
- Dia cobro
- Fecha (PagoFecha)

## Notas
- El reporte tiene 2 paginas: una de metricas agregadas y otra de detalle por cliente.
- La relacion entre tablas se hace por ClaveUnica (concatenacion de CUIL + Credito).
