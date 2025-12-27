# Marketing - Eficiencia de Campañas

## Informacion General
- **Area usuaria:** Marketing / Riesgo
- **Proposito:** Seguimiento de eficiencia de campañas de marketing (SMS, WhatsApp), conversion de ofertas, y analisis de ventas por campaña
- **Frecuencia de actualizacion:** Marketing: Ad hoc / Riesgo: Diaria

## Tablas del Modelo

### BaseCompletaDiaria
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria
- **Filtro:** FechaLiquidacion >= 2024-01-01, excluye botones de arrepentimiento y plan CUPONIZATE
- **Columnas principales:**
  - CreditoId, PersonaId, Nombre, Documento
  - Capital, Credito, Producto, Plan
  - CanalVenta, OrigenOperacion, FechaLiquidacion
  - Canal Venta ok (calculada), campaña 2 (calculada), Flag campaña (calculada)

### Casos Campaña
- **Fuente:** Power Query - Combinacion de tablas Comer, Online, Sucu
- **Proposito:** Clientes alcanzados por campañas de marketing
- **Columnas:**
  - Documento, Origen, Campaña

### Consultas
- **Fuente:** SQL Server - BasesExternas.dbo.ConsultasMKT
- **Proposito:** Consultas de credito generadas por campañas
- **Columnas:**
  - Documento, FechaIngreso, OrigenOperacion, Origen, Estado, Cliente

### Dim_sms-wpp
- **Fuente:** Excel SharePoint (Casos campañas Inactivos.xlsx)
- **Proposito:** Dimension de campañas SMS y WhatsApp
- **Columnas:**
  - ORIGEN, CAMPAÑA, TIPO (Sms/Whatsapp), CANTIDAD

### Ofertas
- **Fuente:** SharePoint - Bases con oferta - DataBI (RiesgoComercio)
- **Proposito:** Ofertas pre-aprobadas por Riesgo
- **Columnas:**
  - Periodo ofertas, Documento, Cuil
  - Tipo de Oferta, Oferta Original, Origen Oferta
  - Clave (calculada: combinacion periodo+documento+origen)

### Dim_estados
- **Fuente:** Tabla manual DAX
- **Proposito:** Mapeo de estados Smarter a estados MKT

### Consumo
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria
- **Proposito:** Dimension de canales ARGEN COMPRAS / FINADI COMPRAS

### Sucursales Limpias
- **Fuente:** Tabla manual
- **Proposito:** Normalizacion de nombres de canales de venta

## Medidas DAX

### Medidas de Campañas (#Measures)

#### Cant. SMS
```dax
COUNT ( 'Casos Campaña'[Documento] )
```

#### Cant. Ventas
```dax
COUNT ( BaseCompletaDiaria[Documento] )
```

#### Cant. Consultas
```dax
COUNT ( Consultas[Documento] )
```

#### Total SMS
```dax
CALCULATE (
    SUM ( 'Dim_sms-wpp'[CANTIDAD] ),
    'Dim_sms-wpp'[TIPO] = "Sms"
)
```

#### Total WPP
```dax
CALCULATE (
    SUM ( 'Dim_sms-wpp'[CANTIDAD] ),
    'Dim_sms-wpp'[TIPO] = "Whatsapp"
)
```

#### % Consultas/SMS
```dax
DIVIDE ( [Cant. Consultas], [Total SMS] + [Total WPP], 0 )
```

#### % Ventas/Consultas
```dax
DIVIDE ( [Cant. Ventas], [Cant. Consultas], 0 )
```

#### Ventas
Capital total vendido (removiendo filtros de campaña).
```dax
CALCULATE (
    SUM ( BaseCompletaDiaria[Capital] ),
    REMOVEFILTERS ( BaseCompletaDiaria[campaña 2] )
)
```

#### Ventas Campaña
Capital vendido atribuido a campañas.
```dax
CALCULATE (
    SUM ( BaseCompletaDiaria[Capital] ),
    BaseCompletaDiaria[Flag campaña] = "SI CAMPAÑA"
)
```

#### Unidades Campaña
```dax
CALCULATE (
    COUNT ( BaseCompletaDiaria[Credito] ),
    BaseCompletaDiaria[Flag campaña] = "SI CAMPAÑA"
)
```

#### %Efi ventas
```dax
DIVIDE ( [Ventas Campaña], [Ventas], 0 )
```

#### Ventas x Cliente
```dax
DIVIDE ( [Cant. Ventas], COUNT ( 'Casos Campaña'[Documento] ) )
```

### Medidas de Ofertas (medidas ofertas)

#### Ofertas ($)
```dax
SUM ( Ofertas[Oferta Original] )
```

#### Ofertas (#)
```dax
COUNTROWS ( Ofertas )
```

#### Capital colocado
```dax
CALCULATE (
    SUM ( BaseCompletaDiaria[Capital] ),
    Ofertas[Clave] <> BLANK ()
)
```

#### Casos vendidos
```dax
CALCULATE (
    COUNTROWS ( BaseCompletaDiaria ),
    Ofertas[Clave] <> BLANK ()
)
```

#### Ticket promedio
```dax
DIVIDE ( [Capital colocado], [Casos vendidos], 0 )
```

#### Eficiencia
```dax
DIVIDE ( [Capital colocado], [Ofertas ($)], 0 )
```

## Columnas Calculadas

### campaña 2 (BaseCompletaDiaria)
Obtiene la campaña relacionada del cliente.

### Flag campaña (BaseCompletaDiaria)
"SI CAMPAÑA" o "NO CAMPAÑA" segun si el documento esta en Casos Campaña.

### Clave (Ofertas)
Clave unica combinando periodo, documento y origen.

## Relaciones
- BaseCompletaDiaria[Documento] -> Casos Campaña[Documento] (Many to One)
- Consultas[Documento] -> Casos Campaña[Documento] (Many to One)
- Consultas[Estado] -> Dim_estados[Smarter] (Many to One)

## Filtros Disponibles
- ORIGEN (campaña)
- CAMPAÑA
- Tipo de Oferta, Origen Oferta
- Origen de la operacion
- FechaLiquidacion (Año/Mes/Dia)

## Notas
- El reporte tiene 6 paginas: ofertas riesgo, ofertas detalle, eficiencia campañas SMS/WPP, consultas, detalle ventas.
- Las campañas se segmentan por origen (Comer, Online, Sucu) y tipo (SMS, WhatsApp).
- La eficiencia mide el ratio entre capital colocado y capital ofertado.
- Los botones de arrepentimiento se excluyen de la base de ventas.
