SELECT
    observation_date,
    last_value(sp500) IGNORE NULLS OVER (
        ORDER BY observation_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS sp500,
    last_value(vixcls) IGNORE NULLS OVER (
        ORDER BY observation_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS vixcls,
    last_value(dff) IGNORE NULLS OVER (
        ORDER BY observation_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS dff
FROM datos_preparados;
