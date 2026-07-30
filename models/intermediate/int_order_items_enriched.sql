-- int_order_items_enriched.sql
-- Join order items with product details; compute margin and categorise order size.

with order_items as (
    select * from {{ ref('stg_order_items') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

enriched as (
    select
        oi.order_item_id,
        oi.order_id,
        oi.product_id,
        oi.quantity,
        oi.unit_price,
        oi.discount_amount,
        oi.gross_amount,
        oi.net_amount,

        p.product_name,
        p.category,
        p.sub_category,
        p.brand,
        p.unit_cost,

        -- Margin
        round(oi.net_amount - (p.unit_cost * oi.quantity), 4)  as gross_margin,
        round(
            safe_divide(
                oi.net_amount - (p.unit_cost * oi.quantity),
                nullif(oi.net_amount, 0)
            ) * 100, 2
        )                                                       as margin_pct,

        -- Order size bucket
        case
            when oi.net_amount < 50    then 'small'
            when oi.net_amount < 200   then 'medium'
            when oi.net_amount < 1000  then 'large'
            else 'enterprise'
        end                                                     as order_size_bucket

    from order_items oi
    left join products p using (product_id)
)

select * from enriched
