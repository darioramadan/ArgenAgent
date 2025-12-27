# Producto - VM - v4 - TEST ROJO

## Informacion General
- **Area usuaria:** Riesgo / Producto
- **Proposito:** Analisis de comportamiento crediticio por producto, vector de mora, caida de cuotas y tasas de evolucion mensual
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### BASE
- **Fuente:** SQL Server - BasesExternas.DataBi.BaseTotal
- **Filtro:** Fecha Liquidacion >= ultimos 3 años
- **Columnas principales:**
  - Credito, Documento, Nombre, Capital
  - Producto, Plan, Origen Credito, Canal Venta
  - Vector Mora, Vector Mora Reducido, Vector Pago
  - Saldo Capital, Total Ctas., Caida
  - Fecha Liquidacion, Fecha, 1er Vto. Imp.

### Medidas
- **Fuente:** Tabla vacia para medidas
- **Proposito:** Contenedor de medidas DAX

### Dim bancos
- **Fuente:** Excel SharePoint (Listado de bancos.xlsx)
- **Proposito:** Clasificacion de bancos por tipo
- **Columnas:**
  - ENTIDAD
  - TIPO DE BANCO

### diccionario canales
- **Fuente:** Excel SharePoint (diccionario_canales.xlsx)
- **Proposito:** Dimension de canales de venta

### Calendario 2
- **Fuente:** Tabla calculada DAX
- **Proposito:** Calendario para comparaciones temporales

## Medidas DAX

### Prom cuotas
```dax
AVERAGE ( BASE[Total Ctas.] )
```

### CAIDO EN 1ER CUOTA
Porcentaje de capital caido en primera cuota.
```dax
DIVIDE (
    CALCULATE (
        SUM ( BASE[Saldo Capital] ),
        CONTAINSSTRING ( BASE[Caida], "1ER" )
    ),
    SUM ( BASE[Capital] ),
    0
)
```

### CAIDO EN 2DA CUOTA
Porcentaje de capital caido en segunda cuota.
```dax
DIVIDE (
    CALCULATE (
        SUM ( BASE[Saldo Capital] ),
        CONTAINSSTRING ( BASE[Caida], "2DA" )
    ),
    SUM ( BASE[Capital] ),
    0
)
```

### Diferencia Mensual
Variacion de capital entre meses.

### Tasa Mensual
Tasa de crecimiento/decrecimiento mensual.

### Narrativa Mensual
Texto dinamico que describe la evolucion mensual.

## Columnas Calculadas

### Agrupaciones por canal
Normalizacion de canales de venta.

### Agrupaciones por banco
Clasificacion de bancos segun tipo.

## Filtros Disponibles
- Producto
- Canal Venta, Origen Credito
- Vector Mora, Vector Mora Reducido
- Fecha Liquidacion (Año/Mes)
- TIPO DE BANCO

## Notas
- Version de prueba (TEST ROJO) del reporte de Producto - VM.
- Incluye analisis de caida en primera y segunda cuota como indicadores de riesgo.
- El calendario se usa para comparaciones temporales entre periodos.
- La narrativa mensual genera texto automatico sobre la evolucion.
