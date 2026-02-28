# 🛒 Análisis de Ventas y Comportamiento de Clientes — Online Retail II UCI

## 🎯 Contexto del Negocio
En el sector retail, comprender el comportamiento de compra de los clientes y la distribución
del revenue es fundamental para tomar decisiones comerciales efectivas. Este proyecto analiza
más de 1 millón de transacciones reales de una tienda minorista online del Reino Unido durante
el periodo 2009–2011, con el objetivo de identificar patrones de ventas, mercados de alto valor
y segmentos de clientes prioritarios.

## 🚀 Objetivo del Proyecto
Transformar datos transaccionales en insights estratégicos que permitan:
- Identificar los productos y mercados que concentran el mayor revenue del negocio.
- Detectar patrones de estacionalidad para optimizar la planificación comercial.
- Segmentar la base de clientes mediante RFM para priorizar acciones de retención y reactivación.
- Cuantificar el impacto de las cancelaciones sobre el revenue total.

## 📊 Alcance del Análisis
- **Datos:** +1 millón de transacciones reales (01/12/2009 — 09/12/2011).
- **Limpieza:** Tratamiento de nulos, duplicados, valores atípicos y separación de cancelaciones.
- **Análisis:** Estacionalidad, concentración geográfica, portafolio de productos y segmentación RFM.
- **Stack completo:** Python → SQL Server → Power BI.

## 💡 Principales Insights

- **Concentración de clientes:** El 23% de los clientes genera el 80% del revenue total,
  validando el Principio de Pareto sobre la base de clientes.
- **Segmento Champions:** 1,297 clientes (22%) concentran el 68.3% del revenue con un
  ticket promedio de £9,143 — perfil mayorista de alto valor.
- **Estacionalidad marcada:** Octubre y noviembre concentran los picos de mayor revenue
  en ambos años, con febrero como el mes más bajo de forma consistente.
- **Dependencia geográfica:** United Kingdom representa el 85.28% del revenue.
  EIRE, Netherlands y Germany lideran los mercados internacionales.
- **Oportunidad de reactivación:** 824 clientes en segmento At Risk con historial
  probado de compra llevan 369 días sin actividad — alto potencial de recuperación.
- **Tasa de cancelación controlada:** 1.86% de cancelaciones con un impacto de
  £1.2M en revenue perdido.

## 🛠️ Enfoque Analítico

El proyecto sigue un flujo end-to-end que simula un entorno profesional real:

1. **Python:** Limpieza, preprocesamiento, EDA y segmentación RFM sobre +1M registros.
2. **SQL Server:** Validación de integridad, corrección de datos y construcción de
   queries analíticas para responder las preguntas de negocio.
3. **Power BI:** Dashboard ejecutivo de 3 páginas conectado directamente a SQL Server.

## 🧠 Impacto en Decisiones de Negocio

- **Retención:** Identificación del segmento Champions como grupo crítico a proteger —
  una caída del 10% representa ~£1.2M menos en revenue.
- **Reactivación:** Segmento At Risk con evidencia suficiente para una campaña
  de reactivación dirigida de alto retorno esperado.
- **Planificación de inventario:** Estacionalidad identificada permite anticipar
  la demanda de Q4 desde agosto, evitando quiebres de stock en temporada alta.
- **Expansión internacional:** EIRE, Netherlands y Germany como mercados
  prioritarios para diversificar la dependencia del mercado doméstico.

## 💻 Tecnologías y Herramientas

- **Lenguaje:** Python
- **Librerías:** Pandas, NumPy, Matplotlib, Seaborn
- **Base de datos:** SQL Server
- **Visualización:** Power BI
- **Control de versiones:** Git & GitHub

## 📂 Estructura del Repositorio

```
├── data/                    # Dataset original Online Retail II UCI
├── notebook/                # Análisis exploratorio y segmentación RFM
├── SQL Server/              # Queries analíticas ejecutadas en SQL Server
├── dashboard/               # Archivo .pbix de Power BI
├── Capturas_dashboard/      # Capturas del dashboard para visualización rápida
├── README.md                # Documentación del proyecto
└── requirements.txt         # Dependencias del entorno
```

## ▶️ Cómo Ejecutar el Proyecto

1. Clonar el repositorio:
```
git clone https://github.com/DiegoTascon94/online-retail-analysis.git
```
2. Instalar dependencias:
```
pip install -r requirements.txt
```
3. Explorar el análisis: Abrir `notebook/` para revisar el proceso completo de
   limpieza, EDA y segmentación RFM.
4. Revisar queries: Abrir `SQL Server/retail_analysis.sql` en SQL Server Management Studio.
5. Explorar el dashboard: Abrir `dashboard/retail_analysis.pbix` en Power BI Desktop.

## 📝 Conclusiones

Este proyecto demuestra cómo un análisis end-to-end sobre datos transaccionales reales
puede transformarse en decisiones comerciales concretas. La combinación de Python,
SQL Server y Power BI refleja un flujo de trabajo profesional donde cada herramienta
cumple un rol específico: limpieza y exploración, validación y consulta, y comunicación
de resultados.

## 🔮 Próximos Pasos / Mejoras Futuras

- **Modelo predictivo de churn:** Implementar un modelo de clasificación sobre
  el segmento At Risk para predecir la probabilidad de abandono antes de que
  migren a Lost.
- **Análisis de cohorts:** Incorporar análisis de cohortes para entender la
  retención de clientes adquiridos en distintos periodos.
- **Automatización del pipeline:** Automatizar el flujo de actualización de datos
  desde Python hacia SQL Server para mantener el dashboard actualizado en tiempo real.
