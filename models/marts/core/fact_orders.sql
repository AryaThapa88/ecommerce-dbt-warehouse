-- fact_orders.sql
-- Central fact table: one row per order, grain = order_id.
-- Surrogate keys generated with dbt_utils.generate_surrogate_key.

{{
  config(
    materialized = 'incremental',
    unique_key   = 'order_id',
    incremental_strategy = 'merge',
    partition_by = {
      "field": "order_date",
      "data_type": "date",
      "granularity": "month"
    },
    cluster_by = ['customer_id', 'status']
  )
}}

with orders as (
    select * from {{ ref('stg_orders') }}
    {% if is_incremental() %}
        where updated_at > (select max(updated_at) from {{ this }})
    {% endif %}
),

items as (
    select
        order_id,
        count(*)              as line_item_count,
        sum(quantity)         as total_quantity,
        sum(gross_amount)     as gross_revenue,
        sum(net_amount)       as net_revenue,
        sum(discount_amount)  as total_discount,
        sum(gross_margin)     as total_margin
    from {{ ref('int_order_items_enriched') }}
    group by 1
),

final as (
    select
        -- Keys
        {{ dbt_utils.generate_surrogate_key(['o.order_id']) }}  as order_key,
        o.order_id,
        o.customer_id,
        o.shipping_country,
        o.status,
        o.currency,

        -- Dates
        date(o.created_at)                                      as order_date,
        date(o.completed_at)                                    as completed_date,
        date_diff(date(o.completed_at), date(o.created_at), day) as fulfillment_days,

        -- Metrics
        coalesce(i.line_item_count, 0)                          as line_item_count,
        coalesce(i.total_quantity, 0)                           as total_quantity,
        coalesce(i.gross_revenue, 0)                            as gross_revenue,
        coalesce(i.net_revenue, 0)                              as net_revenue,
        coalesce(i.total_discount, 0)                           as total_discount,
        coalesce(i.total_margin, 0)                             as total_margin,

        -- Flags
        o.status in ('cancelled','refunded')                    as is_voided,
        o.shipping_country != 'us'                              as is_international,

        -- Audit
        o.created_at,
        o.updated_at,
        current_timestamp()                                     as _dbt_loaded_at

    from orders o
    left join items i using (order_id)
)

select * from final
