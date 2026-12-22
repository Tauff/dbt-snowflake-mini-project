{{ config(
    materialized='incremental',
    unique_key='order_id',
    incremental_strategy='merge'
) }}

select
    order_id,
    order_date,
    status,
    amount,
    customer_id,
    customer_name,
    city,
    _loaded_at
from {{ ref('int_customer_orders') }}

{% if is_incremental() %}
where _loaded_at > (select max(_loaded_at) from {{ this }})
{% endif %}