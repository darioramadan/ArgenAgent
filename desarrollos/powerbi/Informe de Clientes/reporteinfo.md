# Informe de Clientes

## Informacion General
- **Area usuaria:** Comercial / Marketing
- **Proposito:** Analisis de base de clientes, segmentacion por categoria, canales, y deteccion de clientes proximos a cancelar
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Clientes
- **Fuente:** SQL Server - BasesExternas.DataBI.TablaClientes + join con VM_Canal
- **Proposito:** Base de clientes unicos con su peor vector mora y ultima categoria
- **Columnas principales:**
  - CUIL
  - VM_Canal.VectorMora, VM_Canal.VectorPago
  - VM_Canal.CanalVenta, VM_Canal.CategoriaPersona
  - VM_Canal.OrigenOperacion
  - Orde Cat (calculada: orden de categoria)

### CLIENTES PROX A CANCELAR
- **Fuente:** SQL Server - BasesExternas.DataBI.ClientesProxCancelar + join con VM_Canal
- **Proposito:** Clientes con creditos activos proximos a cancelar (pocas cuotas restantes)
- **Filtro:** CuotasImpagasADevengar <= 4
- **Columnas:** Similares a Clientes + CuotasImpagasADevengar

### ClientesCreditosProxCancelar
- **Fuente:** SQL Server - BasesExternas.databi.ClientesCreditosProxCancelar
- **Proposito:** Detalle de creditos proximos a cancelar

### VM_Canal
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria (agregado)
- **Proposito:** Obtener el peor vector mora y ultimo canal por cliente (CUIL)
- **Columnas:**
  - Cuil, VectorMora (max), VectorPago (min)
  - CanalVenta, CategoriaPersona, OrigenOperacion

### Base completa
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal + TiposSexo
- **Proposito:** Base total con sexo del cliente
- **Columnas:** Todas de BaseTotal + SexoDescripcion

### Refis
- **Fuente:** SQL Server - SmarterFinancial.dbo.Acuerdos + BaseCompletaDiaria
- **Proposito:** Clientes con acuerdos activos (refinanciaciones)
- **Columnas:** Cuil, MaxFechaAlta

### Origenes
- **Fuente:** SQL Server - BasesExternas.dbo.BaseTotal
- **Proposito:** Dimension de canales y origenes
- **Columnas:** Canal Venta, Origen Credito

### dim_canalventa_consumo_sucu
- **Fuente:** SQL Server - SmarterFinancial.dbo.BaseCompletaDiaria
- **Proposito:** Canales de consumo (Argen/Finadi Compras)

## Filtros Disponibles
- CategoriaPersona (Nuevo, Plata, Oro, Platino)
- VectorMora, VectorPago
- CanalVenta, OrigenOperacion
- Origen Credito

## Notas
- El reporte segmenta clientes por categoria (Nuevo -> Plata -> Oro -> Platino) segun historial.
- VM_Canal usa el peor VM del cliente (MAX) para identificar riesgo.
- Clientes proximos a cancelar son aquellos con <= 4 cuotas restantes, sin cuotas impagas > 4.
- La tabla Refis identifica clientes con refinanciaciones activas.
