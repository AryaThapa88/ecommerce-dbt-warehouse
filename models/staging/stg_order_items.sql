-- stg_order_items.sql

with source as (
    select * from {{ source('raw_ecommerce', 'order_items') }}
),

renamed as (
    select
        order_item_id,
        order_id,
        product_id,
        cast(quantity   as integer)     as quantity,
        cast(unit_price as numeric)     as unit_price,
        cast(discount   as numeric)     as discount_amount,
        round(cast(quantity as numeric) * cast(unit_price as numeric), 4)
                                        as gross_amount,
        round(
            cast(quantity as numeric) * cast(unit_price as numeric)
            - coalesce(cast(discount as numeric), 0), 4
        )                               as net_amount,
        current_timestamp()             as _dbt_loaded_at

    from source
    where order_item_id is not null
)

select * from renamed
