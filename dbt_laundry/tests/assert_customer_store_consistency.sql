SELECT
    s.sale_id,
    s.customer_id,
    s.store_id AS sales_store_id,
    c.store_id AS customer_store_id

FROM {{ ref('stg_sales') }} s

INNER JOIN {{ ref('stg_customers') }} c
    ON s.customer_id = c.customer_id

WHERE s.store_id != c.store_id