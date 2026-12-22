with source as (
    select * from {{ source('raw', 'raw_orders' )}}
),

cleaned as (
    select
        order_id,
        customer_id,
        order_date,
        lower(trim(status)) as status,
        amount,
        _loaded_at
    from source
    -- Keep only the most recently loaded row per order_id
    qualify row_number() over (
        partition by order_id
        order by _loaded_at desc
    ) = 1
)

select * from cleaned