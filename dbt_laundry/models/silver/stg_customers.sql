SELECT
    CAST(customer_id AS INT64) AS customer_id,
    TRIM(customer_name) AS customer_name,
    CAST(store_id AS INT64) AS store_id,
    _ingested_at,
    _source_file,
    _run_id

FROM {{ source('bronze', 'raw_customers') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY CAST(customer_id AS INT64)
    ORDER BY _ingested_at DESC
) = 1