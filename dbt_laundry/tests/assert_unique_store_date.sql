SELECT
    store_id,
    business_date,
    COUNT(*) AS total_rows

FROM {{ ref('mart_store_performance') }}

GROUP BY
    store_id,
    business_date

HAVING COUNT(*) > 1