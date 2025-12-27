import pandas as pd
import numpy as np

df = pd.read_csv(r'C:\Users\dario\Desktop\temas\argenpesos\ML\analisis_sueldos\analisis_sueldos.csv', sep=';')
df['FechaIngreso'] = pd.to_datetime(df['FechaIngreso'], errors='coerce')
df['Año'] = df['FechaIngreso'].dt.year

# Sueldos promedio Argentina por año (aprox en ARS)
sueldos_ref = {
    2019: 35000, 2020: 45000, 2021: 65000, 2022: 120000,
    2023: 350000, 2024: 800000
}

print('=== ESTADÍSTICAS INGRESO NETO ===')
print(f'Registros: {len(df):,}')
print(f'Media: ${df["IngresoNeto"].mean():,.0f} | Mediana: ${df["IngresoNeto"].median():,.0f}')
print(f'P90: ${df["IngresoNeto"].quantile(0.90):,.0f} | P95: ${df["IngresoNeto"].quantile(0.95):,.0f}')
print(f'P99: ${df["IngresoNeto"].quantile(0.99):,.0f} | P99.9: ${df["IngresoNeto"].quantile(0.999):,.0f}')
print()

print('=== DISTRIBUCIÓN POR AÑO ===')
for año in sorted(df['Año'].dropna().unique()):
    sub = df[df['Año'] == año]['IngresoNeto']
    ref = sueldos_ref.get(int(año), None)
    ref_str = f'(ref ~${ref:,})' if ref else ''
    print(f'{int(año)}: n={len(sub):,} | Med=${sub.median():,.0f} | P95=${sub.quantile(0.95):,.0f} {ref_str}')
print()

print('=== TOP 40 VALORES MÁS ALTOS ===')
top = df.nlargest(40, 'IngresoNeto')[['PersonaId', 'IngresoNeto', 'FechaIngreso', 'EmpleadorCredito']]
for _, r in top.iterrows():
    print(f'${r["IngresoNeto"]:>18,.0f} | {str(r["FechaIngreso"])[:10]} | {str(r["EmpleadorCredito"])[:35]}')
print()

# Análisis de outliers por umbrales
print('=== CONTEO OUTLIERS POR UMBRAL ===')
umbrales = [1000000, 2000000, 3000000, 5000000, 10000000, 50000000, 100000000]
for u in umbrales:
    n = len(df[df['IngresoNeto'] > u])
    pct = n/len(df)*100
    print(f'> ${u/1e6:.0f}M: {n:,} registros ({pct:.3f}%)')
print()

# Patrones sospechosos
print('=== VALORES CON PATRONES SOSPECHOSOS ===')
df['ing_str'] = df['IngresoNeto'].astype(str)
patrones = df[df['ing_str'].str.match(r'^(\d)\1{6,}$|^12345|^87654|^11111|^22222|^88888')]
print(f'Valores con dígitos repetidos/secuenciales: {len(patrones)}')
if len(patrones) > 0:
    for _, r in patrones[['IngresoNeto', 'FechaIngreso']].drop_duplicates().head(20).iterrows():
        print(f'  ${r["IngresoNeto"]:,.0f}')
print()

# Outliers por año (>20x mediana del año)
print('=== OUTLIERS EXTREMOS POR AÑO (>20x mediana) ===')
total_outliers = 0
for año in sorted(df['Año'].dropna().unique()):
    sub = df[df['Año'] == año]
    mediana = sub['IngresoNeto'].median()
    umbral = mediana * 20
    outliers = sub[sub['IngresoNeto'] > umbral]
    if len(outliers) > 0:
        total_outliers += len(outliers)
        print(f'{int(año)}: {len(outliers)} outliers (>{umbral:,.0f})')
print(f'TOTAL: {total_outliers} outliers extremos')
