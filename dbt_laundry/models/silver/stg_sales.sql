SELECT
    CAST(sale_id AS INT64) AS sale_id,
    CAST(sale_date AS DATE) AS sale_date,
    CAST(store_id AS INT64) AS store_id,
    CAST(customer_id AS INT64) AS customer_id,
    CAST(amount AS NUMERIC) AS amount,
    _ingested_at,
    _source_file,
    _run_id

FROM {{ source('bronze', 'raw_sales') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY CAST(sale_id AS INT64)
    ORDER BY _ingested_at DESC
) = 1