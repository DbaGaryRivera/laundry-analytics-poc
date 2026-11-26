SELECT
    'SALE' AS transaction_type,
    sale_id AS transaction_id,
    amount

FROM {{ ref('stg_sales') }}

WHERE amount < 0

UNION ALL

SELECT
    'COST',
    cost_id,
    amount

FROM {{ ref('stg_costs') }}

WHERE amount < 0