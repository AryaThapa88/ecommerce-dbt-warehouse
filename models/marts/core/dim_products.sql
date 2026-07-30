-- dim_products.sql

{{
  config(
    materialized = 'table',
    cluster_by   = ['category', 'brand']
  )
}}

with products as (
    select * from {{ ref('stg_products') }}
),

item_stats as (
    select
        product_id,
        sum(quantity)      as total_units_sold,
        sum(net_amount)    as total_revenue,
        avg(margin_pct)    as avg_margin_pct,
        count(distinct order_id) as order_count
    from {{ ref('int_order_items_enriched') }}
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['p.product_id']) }} as product_key,
        p.product_id,
        p.product_name,
        p.category,
        p.sub_category,
        p.brand,
        p.unit_cost,
        p.list_price,
        p.is_active,
        round(safe_divide(p.list_price - p.unit_cost, nullif(p.list_price, 0)) * 100, 2) as target_margin_pct,

        coalesce(s.total_units_sold, 0) as total_units_sold,
        coalesce(s.total_revenue,    0) as total_revenue,
        coalesce(s.avg_margin_pct,   0) as avg_margin_pct,
        coalesce(s.order_count,      0) as order_count,

        current_timestamp()             as _dbt_loaded_at

    from products p
    left join item_stats s using (product_id)
)

select * from final
