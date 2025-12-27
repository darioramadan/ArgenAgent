# Auditoria

## Informacion General
- **Area usuaria:** Auditoria
- **Proposito:** Control de ventas y gestiones de sucursales
- **Frecuencia de actualizacion:** Diaria

## Tablas del Modelo

### Ventas
- **Fuente:** SQL Server - BasesExternas.DataBI.BaseTotal
- **Filtros aplicados:**
  - Fecha Liquidacion >= 2025-01-01
  - Origen Operacion IN ('Sucursal', 'Sucursal Especial') OR Canal Venta LIKE '%ARGEN COMPRAS%' OR '%FINADI COMPRAS%'
  - Excluye creditos con boton de arrepentimiento (para no ensuciar dato de venta)
- **Transformaciones:** Limpia nombres de canales (quita ARGEN, FINADI, COMPRAS, guiones)

### Gestiones
- **Fuente:** SQL Server - SmarterFinancial.dbo.GestionesMora
- **Filtros aplicados:**
  - Ultimo año desde inicio del mes actual
  - Sucursales especificas (Avellaneda, Berazategui, Lanus, Online, Quilmes, San Fernando, San Justo, San Jose, Solano, Varela, Liniers, Lomas, San Miguel, Laferrere, Moreno, Dulce Hogar, La Gran Dulce, Merlo, San Martin, Lomas 2, Monte Grande, San Miguel 2, Varela 2)
- **Columnas:** Nombre, Documento, Tarea, Respuesta, Fecha, Responsable, Comentarios, Email, SectorUsuario, TiposGestion

### Botones
- **Fuente:** SQL Server - SmarterFinancial.dbo.NotasCredito
- **Proposito:** Identificar creditos con boton de arrepentimiento para excluirlos de Ventas
- **Filtro:** EsBotonDeArrepentimiento = 1

### Calendario
- **Fuente:** DAX - CALENDAR(MIN(Gestiones[Fecha]), MAX(Gestiones[Fecha]))

## Medidas DAX

### Medidas Ventas
- Creditos
- Capital colocado
- Clientes
- Ticket promedio de venta (Cred)
- Ticket promedio venta (Cliente)
- Monto total generado
- Plan promedio

### Medidas Gestiones
- Gestiones
- VS Mes pasado
- Intensidad
- Llamada Saliente VM0
- Envio wsp
- Cobro en linea
- Promesa de pago
- Llamada renovacion

## Relaciones
- Ventas[Fecha Liquidacion] -> LocalDateTable (y otras fechas)
- Gestiones[Fecha] -> Calendario[Date]

## Filtros Disponibles
- Empresa
- Canal Venta / Canal Sin Finadi
- Plan
- Producto
- Fecha Liquidacion (Year/Month)
- Responsable
- Tarea
- Respuesta
- SectorUsuario

## Notas
- Se excluyen creditos con boton de arrepentimiento para no ensuciar el dato de venta real.
- El reporte tiene 2 paginas: una de Ventas y otra de Gestiones.
