-- stg_customers.sql

with source as (
    select * from {{ source('raw_ecommerce', 'customers') }}
),

renamed as (
    select
        customer_id,
        lower(trim(email))                      as email,
        lower(trim(first_name))                 as first_name,
        lower(trim(last_name))                  as last_name,
        lower(trim(country))                    as country,
        cast(created_at as timestamp)           as created_at,
        cast(date_of_birth as date)             as date_of_birth,
        -- Derived
        date_diff(
            current_date(),
            cast(date_of_birth as date),
            year
        )                                       as age_years,
        current_timestamp()                     as _dbt_loaded_at

    from source
    where customer_id is not null
)

select * from renamed
