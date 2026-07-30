-- dim_customers.sql
-- Customer dimension with SCD Type 1 (overwrite) and lifetime metrics.

{{
  config(
    materialized = 'table',
    cluster_by   = ['country', 'customer_segment']
  )
}}

with customers as (
    select * from {{ ref('stg_customers') }}
),

orders_summary as (
    select * from {{ ref('int_customer_orders_summary') }}
),

final as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['c.customer_id']) }} as customer_key,

        c.customer_id,
        c.email,
        c.first_name,
        c.last_name,
        initcap(c.first_name || ' ' || c.last_name)               as full_name,
        c.country,
        c.date_of_birth,
        c.age_years,
        c.created_at                                               as customer_since,

        -- Lifetime metrics (from int layer)
        coalesce(o.total_orders, 0)                                as total_orders,
        coalesce(o.lifetime_value, 0)                              as lifetime_value,
        coalesce(o.avg_order_value, 0)                             as avg_order_value,
        o.first_order_at,
        o.last_order_at,
        coalesce(o.days_since_last_order, 9999)                    as days_since_last_order,
        coalesce(o.customer_segment, 'no_orders')                  as customer_segment,

        -- Churn flag: no purchase in 180 days
        coalesce(o.days_since_last_order, 9999) > 180             as is_churned,

        current_timestamp()                                        as _dbt_loaded_at

    from customers c
    left join orders_summary o using (customer_id)
)

select * from final
