with source as (
    select * from {{ source('raw', 'raw_customers') }}
),

renamed as (
    select
        customer_id,
        trim(customer_name) as customer_name,
        lower(trim(email)) as email,
        trim(city) as city,
        _loaded_at
    from source
)

select * from renamed