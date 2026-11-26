WITH bronze_sales AS (

    SELECT
        COALESCE(SUM(CAST(amount AS NUMERIC)), 0) AS revenue
    FROM {{ source('bronze', 'raw_sales') }}

),

bronze_costs AS (

    SELECT
        COALESCE(SUM(CAST(amount AS NUMERIC)), 0) AS costs
    FROM {{ source('bronze', 'raw_costs') }}

),

silver_sales AS (

    SELECT COALESCE(SUM(amount), 0) AS revenue
    FROM {{ ref('stg_sales') }}

),

silver_costs AS (

    SELECT COALESCE(SUM(amount), 0) AS costs
    FROM {{ ref('stg_costs') }}

),

gold AS (

    SELECT
        COALESCE(SUM(revenue), 0) AS revenue,
        COALESCE(SUM(costs), 0) AS costs
    FROM {{ ref('mart_store_performance') }}

)

SELECT
    b.revenue AS bronze_revenue,
    s.revenue AS silver_revenue,
    g.revenue AS gold_revenue,

    bc.costs AS bronze_costs,
    sc.costs AS silver_costs,
    g.costs AS gold_costs

FROM bronze_sales b
CROSS JOIN bronze_costs bc
CROSS JOIN silver_sales s
CROSS JOIN silver_costs sc
CROSS JOIN gold g

WHERE b.revenue != s.revenue
   OR s.revenue != g.revenue
   OR bc.costs != sc.costs
   OR sc.costs != g.costs