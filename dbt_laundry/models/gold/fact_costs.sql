{{ config(
    partition_by={
        "field": "cost_date",
        "data_type": "date",
        "granularity": "day"
    },
    cluster_by=["store_id"]
) }}

SELECT
    cost_id,
    cost_date,
    store_id,
    category,
    amount AS cost_amount,
    _ingested_at

FROM {{ ref('stg_costs') }}
