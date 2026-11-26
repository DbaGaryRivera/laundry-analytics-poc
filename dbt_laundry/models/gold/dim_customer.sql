SELECT
    customer_id,
    customer_name,
    store_id

FROM {{ ref('stg_customers') }}