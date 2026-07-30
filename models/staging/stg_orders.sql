-- stg_orders.sql
-- Cleans and renames raw orders. No business logic — only rename, cast, filter.

with source as (
    select * from {{ source('raw_ecommerce', 'orders') }}
),

renamed as (
    select
        order_id,
        customer_id,
        lower(trim(status))                         as status,
        currency,
        lower(trim(shipping_country))               as shipping_country,
        cast(created_at as timestamp)               as created_at,
        cast(updated_at as timestamp)               as updated_at,
        cast(completed_at as timestamp)             as completed_at,
        -- Audit columns
        current_timestamp()                         as _dbt_loaded_at

    from source
    where order_id is not null
)

select * from renamed
