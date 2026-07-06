-- Análisis 1: Impacto de la volatilidad (VIX) en el rendimiento diario del S&P 500
WITH market_regimes AS (
    SELECT
        observation_date,
        sp500,
        vixcls,
        ((sp500 - LAG(sp500, 1) OVER (ORDER BY observation_date)) / LAG(sp500, 1) OVER (ORDER BY observation_date)) * 100 AS daily_return,
        CASE
            WHEN vixcls >= 25.0 THEN 'Alta Volatilidad (Estrés)'
            WHEN vixcls <= 15.0 THEN 'Baja Volatilidad (Complacencia)'
            ELSE 'Normalidad'
        END AS regimen_mercado
    FROM db_oraculo_riesgo.datos_curados_final
)
SELECT 
    regimen_mercado,
    COUNT(*) AS numero_dias,
    ROUND(AVG(vixcls), 2) AS promedio_vix,
    ROUND(AVG(daily_return), 4) AS rendimiento_medio_diario_sp500
FROM market_regimes
GROUP BY regimen_mercado;

-- Análisis 2: Impacto de las fases de Política Monetaria (Tipos de interés DFF)
SELECT
    CASE
        WHEN dff <= 1.0 THEN '0% - 1% (Tipos Cero/Estímulo)'
        WHEN dff > 1.0 AND dff < 3.0 THEN '1% - 3% (Tipos Moderados)'
        ELSE '> 3% (Política Restrictiva)'
    END AS tramo_tipos_interes,
    MIN(observation_date) AS fecha_inicio_contexto,
    MAX(observation_date) AS fecha_fin_contexto,
    ROUND(AVG(sp500), 2) AS valor_medio_sp500,
    ROUND(AVG(dff), 2) AS promedio_tasa_dff
FROM db_oraculo_riesgo.datos_curados_final
GROUP BY 
    CASE
        WHEN dff <= 1.0 THEN '0% - 1% (Tipos Cero/Estímulo)'
        WHEN dff > 1.0 AND dff < 3.0 THEN '1% - 3% (Tipos Moderados)'
        ELSE '> 3% (Política Restrictiva)'
