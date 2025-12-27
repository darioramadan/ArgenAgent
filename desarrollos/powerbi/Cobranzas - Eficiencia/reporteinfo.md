# Cobranzas - Eficiencia

## Informacion General
- **Area usuaria:** Cobranzas
- **Proposito:** Medir eficiencia de gestores de cobranza, seguimiento de recupero vs objetivos asignados
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### AsignacionTotal
- **Fuente:** SQL Server - SmarterFinancial.dbo.AsignacionesGestionMora + BasesExternas.DataBi.BaseTotal
- **Filtro:** FechaAsignacion >= '2024-02-01', Gestor NOT NULL
- **Columnas principales:**
  - Empresa, PersonaId, Documento, Nombre, Cuil, Legajo
  - CreditoId, Credito, Capital, Interes, Producto, Plan
  - FechaAsignacion, FechaGestion, AsignadoPor, Gestor, Motivo
  - Vector Mora, Vector Pago, VM Reducido (calculada), VM acuerdo (calculada)
  - Saldo Vencido, Saldo Total, SaldoVencido_2, SaldoVencido_3
  - Punitorios, Cobranza, Cargos
  - Objetivo1 (calculada), Objetivo2 (calculada)
  - Herramienta (calculada), Flag cancelado (calculada)
  - Domicilio, Localidad, Provincia, Telefono
  - F.Ult.Pago, Importe Ult.Pago, Caja Ultimo Pago
  - 1er Vto. Imp., Cuotas Pagas, Cuotas Impagas

### Subdiario
- **Fuente:** SQL Server - SmarterFinancial.dbo.Foto_SubdiarioCobranzasMesActual + SubdiarioMesAnterior
- **Columnas principales:**
  - EmpresId, CreditoNumero, COMB_KEY (calculada)
  - PagoCapital, PagoInteres, PagoCargos, PagoCargosCobranza, PagoPunitorios
  - PagoFecha, PagoFechaAplicacion, PagoCaja
  - CuotaVencimiento, CuotaImporte

### Dim_usuarios
- **Fuente:** Excel SharePoint (User Smarter.xlsx)
- **Proposito:** Mapear usuario Smarter a nombre legible
- **Columnas:**
  - User Smarter (text)
  - Nombre (text)

### Objetivos
- **Fuente:** Tabla embebida en modelo
- **Proposito:** Porcentaje objetivo de recupero por tramo de Vector Mora
- **Columnas:**
  - VM (int) - tramo de vector mora
  - Objetivo (number) - porcentaje objetivo

### dim cajas
- **Fuente:** Excel SharePoint (Cajas.xlsx)
- **Proposito:** Clasificar cajas de pago por herramienta (CBU, PV, TD)
- **Columnas:**
  - CajaUltimoPago (text)
  - Herramienta (text)

## Medidas DAX

### RecuperoTotalMesActual
Suma total de recupero incluyendo punitorios.
```dax
SUM ( Subdiario[PagoCapital] )
    + SUM ( Subdiario[PagoInteres] )
    + SUM ( Subdiario[PagoPunitorios] )
```

### RecuperoCuotaMesActual
Suma de recupero de cuota (sin punitorios, con cargos).
```dax
SUM ( Subdiario[PagoCapital] )
    + SUM ( Subdiario[PagoInteres] )
    + SUM ( Subdiario[PagoCargosCobranza] )
    + SUM ( Subdiario[PagoCargos] )
```

### RecuperoPunitoriosMesActual
Suma de punitorios cobrados.
```dax
SUM ( Subdiario[PagoPunitorios] )
```

### Cant. Casos
Cantidad de casos (creditos) asignados.
```dax
COUNT ( AsignacionTotal[&] )
```

### Cant. Clientes
Cantidad de clientes unicos asignados.
```dax
DISTINCTCOUNT ( AsignacionTotal[Documento] )
```

### FaltaMesActual
Monto faltante para cumplir objetivo. Muestra check si cumplio.
```dax
IF (
    ( SUM ( AsignacionTotal[Objetivo1] ) - [RecuperoCuotaMesActual] ) > 0,
    ( SUM ( AsignacionTotal[Objetivo1] ) - [RecuperoCuotaMesActual] ),
    UNICHAR ( 9989 ) & " Cumplio objetivo"
)
```

### Falta/Obj
Porcentaje faltante respecto al objetivo.
```dax
DIVIDE (
    ( SUM ( AsignacionTotal[Objetivo1] ) - [RecuperoCuotaMesActual] ),
    SUM ( AsignacionTotal[Objetivo1] ),
    0
)
```

## Columnas Calculadas

### VM Reducido (AsignacionTotal)
Vector mora reducido, tope en 6.
```dax
VAR VM_Acuerdo_Eval =
    IF(ISBLANK(AsignacionTotal[VM acuerdo]),
       AsignacionTotal[Vector Mora],
       AsignacionTotal[VM acuerdo])
RETURN
    IF(VM_Acuerdo_Eval >= 6, 6, VM_Acuerdo_Eval)
```

### Objetivo1 (AsignacionTotal)
Objetivo monetario = Saldo vencido * porcentaje objetivo segun VM.
```dax
AsignacionTotal[SaldoVencido_3] * RELATED(Objetivos[Objetivo])
```

### Herramienta (AsignacionTotal)
Clasifica el medio de pago usando dimension de cajas.
```dax
VAR _buscarv =
    LOOKUPVALUE(
        'dim cajas'[Herramienta],
        'dim cajas'[CajaUltimoPago],
        AsignacionTotal[Caja Ultimo Pago]
    )
RETURN
    IF( _buscarv = BLANK(), "Otros", _buscarv )
```

### VM acuerdo (AsignacionTotal)
Meses desde primer vencimiento del acuerdo hasta hoy.
```dax
IF(
    DATEDIFF(AsignacionTotal[Primer Vto. Acuerdo], TODAY(), MONTH) < 0,
    0,
    DATEDIFF(AsignacionTotal[Primer Vto. Acuerdo], TODAY(), MONTH)
)
```

### Flag cancelado (AsignacionTotal)
Meses entre asignacion y cancelacion.
```dax
DATEDIFF(AsignacionTotal[FechaAsignacion], AsignacionTotal[FechaCancelOk], MONTH)
```

## Relaciones
- AsignacionTotal[Saldo_vencido.VM 3-4] -> Objetivos[VM] (Many to One)
- AsignacionTotal[Gestor] -> Dim_usuarios[User Smarter] (Many to One)
- Subdiario[COMB_KEY] -> AsignacionTotal[&] (Many to One)

## Filtros Disponibles
- Gestor (via Dim_usuarios.Nombre)
- Herramienta (CBU, PV, TD, Otros)
- VM Reducido (0-6)
- Fecha Asignacion (Year/Month/Day)
- Fecha Pago (Year/Month)

## Notas
- El reporte tiene 3 paginas: metricas por gestor, detalle por cliente, y vista de acuerdos.
- La clave de relacion principal es COMB_KEY = Empresa + CreditoNumero.
- Los objetivos varian por tramo de VM (a mayor mora, menor % objetivo).
- Se excluyen registros sin gestor asignado.
