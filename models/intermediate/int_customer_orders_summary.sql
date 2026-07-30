-- int_customer_orders_summary.sql
-- Pre-aggregate per-customer order metrics for use in customer dimension.

with orders as (
    select * from {{ ref('stg_orders') }}
    where status not in ('cancelled', 'refunded')
),

items as (
    select * from {{ ref('int_order_items_enriched') }}
),

order_totals as (
    select
        order_id,
        sum(net_amount)   as order_net_amount,
        sum(gross_margin) as order_margin
    from items
    group by 1
),

customer_agg as (
    select
        o.customer_id,
        count(distinct o.order_id)                  as total_orders,
        sum(ot.order_net_amount)                    as lifetime_value,
        avg(ot.order_net_amount)                    as avg_order_value,
        min(o.created_at)                           as first_order_at,
        max(o.created_at)                           as last_order_at,
        date_diff(
            current_date(),
            date(max(o.created_at)),
            day
        )                                           as days_since_last_order,
        -- RFM buckets (simple version)
        case
            when count(distinct o.order_id) >= 10  then 'champion'
            when count(distinct o.order_id) >= 5   then 'loyal'
            when count(distinct o.order_id) >= 2   then 'potential'
            else 'new'
        end                                         as customer_segment

    from orders o
    left join order_totals ot using (order_id)
    group by 1
)

select * from customer_agg
