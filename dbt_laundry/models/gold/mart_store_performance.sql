WITH revenue AS (

    SELECT
        store_id,
        sale_date AS business_date,
        SUM(revenue_amount) AS revenue

    FROM {{ ref('fact_sales') }}

    GROUP BY
        store_id,
        sale_date

),

costs AS (

    SELECT
        store_id,
        cost_date AS business_date,
        SUM(cost_amount) AS costs

    FROM {{ ref('fact_costs') }}

    GROUP BY
        store_id,
        cost_date

),

financial_performance AS (

    SELECT
        COALESCE(r.store_id, c.store_id) AS store_id,
        COALESCE(
            r.business_date,
            c.business_date
        ) AS business_date,

        COALESCE(r.revenue, 0) AS revenue,
        COALESCE(c.costs, 0) AS costs

    FROM revenue r

    FULL OUTER JOIN costs c
        ON r.store_id = c.store_id
        AND r.business_date = c.business_date

)

SELECT
    f.business_date,
    f.store_id,
    s.store_name,
    s.company,
    f.revenue,
    f.costs,

    f.revenue - f.costs AS profit,

    ROUND(
        SAFE_DIVIDE(
            f.revenue - f.costs,
            f.revenue
        ) * 100,
        2
    ) AS margin_pct

FROM financial_performance f

LEFT JOIN {{ ref('dim_store') }} s
    ON f.store_id = s.store_id