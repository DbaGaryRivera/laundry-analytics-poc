SELECT
    store_id,
    store_name,
    company

FROM {{ ref('stg_stores') }}