-- stg_products.sql

with source as (
    select * from {{ source('raw_ecommerce', 'products') }}
),

renamed as (
    select
        product_id,
        lower(trim(name))               as product_name,
        lower(trim(category))           as category,
        lower(trim(sub_category))       as sub_category,
        lower(trim(brand))              as brand,
        cast(unit_cost  as numeric)     as unit_cost,
        cast(list_price as numeric)     as list_price,
        cast(is_active  as boolean)     as is_active,
        current_timestamp()             as _dbt_loaded_at

    from source
    where product_id is not null
)

select * from renamed
