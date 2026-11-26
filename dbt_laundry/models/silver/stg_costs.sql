SELECT
    CAST(cost_id AS INT64) AS cost_id,
    CAST(cost_date AS DATE) AS cost_date,
    CAST(store_id AS INT64) AS store_id,
    UPPER(TRIM(category)) AS category,
    CAST(amount AS NUMERIC) AS amount,
    _ingested_at,
    _source_file,
    _run_id

FROM {{ source('bronze', 'raw_costs') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY CAST(cost_id AS INT64)
    ORDER BY _ingested_at DESC
) = 1