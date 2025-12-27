import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

# Cargar datos
df = pd.read_csv(r'C:\Users\dario\Desktop\analisis_sueldos.csv', sep=';', decimal=',')
df['IngresoNeto'] = pd.to_numeric(df['IngresoNeto'], errors='coerce')
df['IngresoConsiderado'] = pd.to_numeric(df['IngresoConsiderado'], errors='coerce')

# Orden de buckets
orden_buckets = ['0 - 100k', '100k - 200k', '200k - 300k', '300k - 400k', '400k - 500k',
                 '500k - 600k', '600k - 700k', '700k - 800k', '800k - 900k', '900k - 1M',
                 '1M - 2M', '2M - 3M', '3M - 4M', '4M - 5M', '>= 5M']

fig, axes = plt.subplots(2, 2, figsize=(14, 10))

# 1. Distribución de buckets - IngresoNeto
ax1 = axes[0, 0]
bucket_neto = df['Bucket_IngresoNeto'].value_counts()
bucket_neto = bucket_neto.reindex([b for b in orden_buckets if b in bucket_neto.index])
ax1.barh(bucket_neto.index, bucket_neto.values, color='steelblue')
ax1.set_xlabel('Cantidad')
ax1.set_title('Distribución Bucket IngresoNeto')
ax1.invert_yaxis()

# 2. Distribución de buckets - IngresoConsiderado
ax2 = axes[0, 1]
bucket_cons = df['Bucket_IngresoConsiderado'].value_counts()
bucket_cons = bucket_cons.reindex([b for b in orden_buckets if b in bucket_cons.index])
ax2.barh(bucket_cons.index, bucket_cons.values, color='coral')
ax2.set_xlabel('Cantidad')
ax2.set_title('Distribución Bucket IngresoConsiderado')
ax2.invert_yaxis()

# 3. Scatter plot: IngresoNeto vs IngresoConsiderado (filtrado)
ax3 = axes[1, 0]
df_clean = df[(df['IngresoNeto'] > 0) & (df['IngresoNeto'] < 5000000) &
              (df['IngresoConsiderado'] > 0) & (df['IngresoConsiderado'] < 5000000)]
ax3.scatter(df_clean['IngresoNeto'], df_clean['IngresoConsiderado'], alpha=0.1, s=1)
ax3.plot([0, 5000000], [0, 5000000], 'r--', label='Linea 1:1')
ax3.set_xlabel('IngresoNeto')
ax3.set_ylabel('IngresoConsiderado')
ax3.set_title('Dispersión: Neto vs Considerado (< $5M)')
ax3.legend()

# 4. Heatmap de buckets cruzados
ax4 = axes[1, 1]
matriz = pd.crosstab(df['Bucket_IngresoNeto'], df['Bucket_IngresoConsiderado'])
# Reordenar
matriz = matriz.reindex(index=[b for b in orden_buckets if b in matriz.index],
                        columns=[b for b in orden_buckets if b in matriz.columns])
im = ax4.imshow(matriz.values, cmap='YlOrRd', aspect='auto')
ax4.set_xticks(range(len(matriz.columns)))
ax4.set_yticks(range(len(matriz.index)))
ax4.set_xticklabels(matriz.columns, rotation=45, ha='right', fontsize=7)
ax4.set_yticklabels(matriz.index, fontsize=7)
ax4.set_xlabel('Bucket IngresoConsiderado')
ax4.set_ylabel('Bucket IngresoNeto')
ax4.set_title('Matriz Cruzada de Buckets')
plt.colorbar(im, ax=ax4)

plt.tight_layout()
plt.savefig(r'C:\Users\dario\Desktop\analisis_sueldos_graficos.png', dpi=150)
plt.show()

# Resumen en consola
print("\n=== RESUMEN ESTADISTICO ===")
print(f"Total registros: {len(df):,}")
print(f"\nIngresoNeto:")
print(f"  - Ceros: {(df['IngresoNeto']==0).sum():,} ({(df['IngresoNeto']==0).sum()/len(df)*100:.1f}%)")
print(f"  - Nulos: {df['IngresoNeto'].isna().sum():,}")
print(f"\nIngresoConsiderado:")
print(f"  - Ceros: {(df['IngresoConsiderado']==0).sum():,} ({(df['IngresoConsiderado']==0).sum()/len(df)*100:.1f}%)")
print(f"  - Nulos: {df['IngresoConsiderado'].isna().sum():,}")
