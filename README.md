# AWS Batch Data Pipeline: Análisis Macroeconómico (S&P 500) 📈☁️

Implementación end-to-end de un pipeline de datos (ETL) en la nube de AWS diseñado para la ingesta, estandarización, control de calidad y modelado analítico de series temporales financieras. 

El proyecto resuelve un problema clásico en el análisis financiero: **la discontinuidad de datos producida por los cierres de mercado** (fines de semana y festivos), que distorsionan el cálculo de tendencias y el modelado cuantitativo.

## 🎯 Objetivo y Caso de Uso
Cruzar la evolución del índice bursátil **S&P 500** con indicadores clave del banco central estadounidense (FED): el índice de volatilidad (**VIX**) y los tipos de interés de los fondos federales (**DFF**).

El resultado es un dataset depurado, continuo a nivel diario y validado, listo para ser explotado por equipos de análisis de riesgos y gestión de activos para la toma de decisiones estratégicas.

## 🏗️ Arquitectura Cloud (Serverless)

El sistema sigue una arquitectura de Data Lake por zonas (Raw y Curated) utilizando procesamiento por lotes (Batch) sin servidores dedicados:

1. **Almacenamiento (Data Lake):** Amazon S3 (Capas Raw y Curated).
2. **Catalogación:** AWS Glue Crawlers y Data Catalog para inferencia automática de esquemas.
3. **Gobierno y Calidad del Dato:** AWS Glue Data Quality (Auditoría de ingesta).
4. **Procesamiento y Transformación:** Clúster distribuido Spark SQL mediante AWS Glue Studio.
5. **Capa de Consumo (Auditoría):** Amazon Athena (SQL Serverless).
6. **Business Intelligence:** Power BI conectado a archivos optimizados (Parquet) exportados desde S3.

## 🛡️ Control de Calidad del Dato (Data Quality)
Para evitar el procesamiento de datos corruptos e incurrir en costes innecesarios, se implementó un nodo de filtrado temprano (Ruleset) que evalúa:
* **Unicidad:** Validación de claves primarias temporales sin duplicados.
* **Completitud:** Exigencia de >95% de completitud en métricas clave (ej. valor del S&P 500) para autorizar la ejecución del clúster.

## ⚙️ Transformación y Resolución de Series Temporales
El corazón del pipeline reside en la resolución de vacíos de cotización en días inhábiles. Se implementó una transformación analítica avanzada utilizando **Window Functions en Apache Spark SQL** para arrastrar de forma inteligente el último precio de cierre válido:

```sql
SELECT
    observation_date,
    last_value(sp500) IGNORE NULLS OVER (
        ORDER BY observation_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS sp500,
    -- (Lógica replicada para los indicadores VIX y DFF)
FROM datos_preparados
