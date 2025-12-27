# Cobranzas - Estudios

## Informacion General
- **Area usuaria:** Cobranzas
- **Proposito:** Seguimiento de eficiencia de estudios juridicos externos que gestionan cartera morosa, con analisis por vuelta de gestion y categoria de mora
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### SubdiarioMesACTUAL
- **Fuente:** SQL Server - BasesExternas.dbo.SubdiarioEstudios
- **Proposito:** Pagos del mes actual, enriquecido con marcas de cancelados EPB, regularizaciones y excepciones
- **Columnas principales:**
  - COMB_KEY, CreditoNumero, CuotaImporte
  - PersonaCuil, PersonaDocumento, PersonaNombre
  - CreditoEstudio, CreditoCanalVenta, CreditoEstado
  - PagoCapital, PagoInteres, PagoCargos, PagoCargosCobranza, PagoPunitorios
  - PagoFecha, PagoFechaAplicacion, PagoCaja, PagoOrigen, PagoResponsable
  - Sucursal, SucursalCobro
  - TieneAcuerdo, MaxFechaAlta
  - Cancelado EPB (Si/No), Regularizacion (Si/No), Excepcion EPB (Si/No)
  - Clasificacion Acuerdo (calculada), Clasificacion Acuerdo (Cierre) (calculada)
  - Clasificacion PagoCaja (calculada)

### BaseCompletaDiaria
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria + APERTURA + tablas auxiliares
- **Proposito:** Datos completos de clientes morosos asignados a estudios
- **Columnas principales:**
  - COMB_KEY, Comb_key3, ID Limpio (calculada)
  - Nombre, Documento, Cuil, Credito, Legajo
  - VectorMora, VectorPago, Deuda, SaldoVencido, SaldoTotal
  - Tercerizado (estudio asignado)
  - Producto, Plan, CanalVenta, Sucursal
  - FechaPrevisionado, FechaUltimoPago, PrimerVencimientoImpago
  - TieneAcuerdo, NumeroAcuerdo
  - APERTURA.Deuda, APERTURA.1er Vto. Imp., APERTURA.Marca EPB
  - Categoria de Mora (calculada), Categoria de Mora (orden) (calculada)
  - Agrupacion de Vuelta (calculada: 1ER, 2DA, 3ER VUELTA, OTROS)
  - Deuda_real (calculada), Ult_pago_real (calculada)

### dim_categoria
- **Fuente:** Tabla calculada DAX desde BaseCompletaDiaria
- **Proposito:** Dimension de categorias de mora para filtros
- **Columnas:**
  - Categoria de Mora (text)
  - Categoria de Mora (orden) (int)

### dim_estudios
- **Fuente:** Tabla calculada DAX desde SubdiarioMesACTUAL
- **Proposito:** Dimension de estudios juridicos para filtros
- **Columnas:**
  - CreditoEstudio (text)
  - Tercerizado (limpio) (calculada)
  - Filtrar estudio (calculada)

### TipoInforme
- **Fuente:** Tabla calculada DAX
- **Proposito:** Selector para alternar entre Informe Actual e Informe Cierre
- **Columnas:**
  - TipoInforme (text)
  - TipoInforme Orden (int)

### DEBITOS EPB
- **Fuente:** Excel SharePoint (DEBITOS SEPTIEMBRE 2024 - EPB.xlsx)
- **Proposito:** Debitos especiales de EPB por tramo de vuelta
- **Columnas:**
  - Empresa, Estudio, Tramo, Nombre, Documento
  - Fecha, ImportePago, Caja
  - Posee Acuerdo Activo

## Medidas DAX

### RecuperoCuotaMesActual
Suma de recupero con logica especial para EPB y debitos por vuelta.
```dax
VAR Recupero =
    SUM ( SubdiarioMesActual[PagoCapital] )
        + SUM ( SubdiarioMesActual[PagoInteres] )
        + SUM ( SubdiarioMesActual[PagoPunitorios] )
        + SUM ( SubdiarioMesActual[PagoCargosCobranza] )
        + SUM ( SubdiarioMesActual[PagoCargos] )
-- Logica adicional para EPB, Regularizaciones, Excepciones y Debitos por vuelta
RETURN ...
```

### Deuda
```dax
SUM ( BaseCompletaDiaria[Deuda_real] )
```

### Deuda Total Aislada
Deuda filtrada por estudio activo y categoria de mora seleccionada.
```dax
CALCULATE (
    [Deuda],
    dim_estudios[Filtrar estudio] = 1,
    BaseCompletaDiaria[Categoria de Mora]
        IN VALUES ( dim_categoria[Categoria de Mora] ),
    CROSSFILTER ( BaseCompletaDiaria[ID Limpio], SubdiarioMesACTUAL[Comb_key3], ONEWAY )
)
```

### Eficiencia
Porcentaje de recupero sobre deuda.
```dax
VAR _eficiencia =
    DIVIDE (
        [RecuperoCuotaMesActual],
        [Deuda Total Aislada],
        0
    )
RETURN
    IF (
        ( [RecuperoCuotaMesActual] = 0 || ISBLANK ( [RecuperoCuotaMesActual] ) )
            && NOT ISBLANK ( [Deuda Total Aislada] ),
        0,
        _eficiencia
    )
```

### % Participacion x vuelta
Porcentaje del recupero respecto al total.
```dax
VAR _all = CALCULATE ( [RecuperoCuotaMesActual], ALLSELECTED () )
RETURN DIVIDE ( [RecuperoCuotaMesActual], _all, 0 )
```

## Columnas Calculadas

### Categoria de Mora (BaseCompletaDiaria)
Clasifica segun antiguedad de mora basado en ultimo pago vs primer vencimiento impago.

### Agrupacion de Vuelta (BaseCompletaDiaria)
Agrupa en 1ER VUELTA, 2DA VUELTA, 3ER VUELTA u OTROS segun categoria de mora.

### Clasificacion PagoCaja (SubdiarioMesACTUAL)
Clasifica la caja de pago (ej: DEBITOS, EFECTIVO, etc.) basado en PagoCaja.

### Clasificacion Acuerdo / Clasificacion Acuerdo (Cierre) (SubdiarioMesACTUAL)
Clasifica si el pago es Con Acuerdo, A Cuenta, Cancelado EPB, Regularizacion o Excepcion EPB.

### Tercerizado (limpio) (dim_estudios)
Normaliza nombre del estudio (ej: agrupa GESPO).

## Relaciones
- SubdiarioMesACTUAL[Comb_key3] -> BaseCompletaDiaria[ID Limpio] (Many to One)
- SubdiarioMesACTUAL[CreditoEstudio] -> dim_estudios[CreditoEstudio] (Many to One)
- BaseCompletaDiaria[Categoria de Mora] -> dim_categoria[Categoria de Mora] (Many to One)

## Filtros Disponibles
- Estudio / Tercerizado (limpio)
- Tipo Informe (Actual / Cierre)
- Categoria de Mora
- Agrupacion de Vuelta
- Clasificacion PagoCaja
- Clasificacion Acuerdo (Cierre)
- Fecha Pago (Year/Month/Day)

## Notas
- EPB (Estudio Puente Bermudez) tiene logica especial: debitos se cargan desde Excel separado.
- "Cancelado EPB" indica creditos cancelados por EPB, se marcan como PagoCajaEPB.
- Regularizaciones y Excepciones se identifican mediante tablas auxiliares.
- El reporte tiene 4 paginas: resumen, detalle de pagos, analisis por vuelta, y eficiencia por categoria.
- La relacion principal usa Comb_key3 = CreditoNumero + CuotaImporte para evitar duplicados.
