{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='sale_id',
    partition_by={
        "field": "sale_date",
        "data_type": "date",
        "granularity": "day"
    },
    cluster_by=["store_id"],
    on_schema_change='fail'
) }}

SELECT
    sale_id,
    sale_date,
    store_id,
    customer_id,
    amount AS revenue_amount,
    _ingested_at

FROM {{ ref('stg_sales') }}

{% if is_incremental() %}

WHERE _ingested_at >= (
    SELECT COALESCE(
        MAX(_ingested_at),
        TIMESTAMP('1970-01-01')
    )
    FROM {{ this }}
)

{% endif %}