-- fct_revenue_by_segment.sql
-- Daily revenue and order counts broken down by customer segment and country.
-- Powers the marketing dashboard.

{{
  config(
    materialized = 'table',
    partition_by = {"field": "order_date", "data_type": "date", "granularity": "month"}
  )
}}

with orders as (
    select * from {{ ref('fact_orders') }}
    where not is_voided
),

customers as (
    select customer_id, customer_segment, country
    from {{ ref('dim_customers') }}
),

daily as (
    select
        o.order_date,
        c.country,
        c.customer_segment,
        count(distinct o.order_id)   as order_count,
        count(distinct o.customer_id) as unique_customers,
        sum(o.net_revenue)           as net_revenue,
        sum(o.total_margin)          as total_margin,
        avg(o.net_revenue)           as avg_order_value,
        round(
            safe_divide(sum(o.total_margin), sum(o.net_revenue)) * 100, 2
        )                            as blended_margin_pct

    from orders o
    left join customers c using (customer_id)
    group by 1, 2, 3
)

select * from daily
