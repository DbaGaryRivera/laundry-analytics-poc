SELECT
    CAST(store_id AS INT64) AS store_id,
    TRIM(store_name) AS store_name,
    TRIM(company) AS company,
    _ingested_at,
    _source_file,
    _run_id

FROM {{ source('bronze', 'raw_stores') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY CAST(store_id AS INT64)
    ORDER BY _ingested_at DESC
) = 1