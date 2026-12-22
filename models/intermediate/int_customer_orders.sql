{{ config(materialized='view') }}

with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
)

select
    orders.order_id,
    orders.order_date,
    orders.status,
    orders.amount,
    customers.customer_id,
    customers.customer_name,
    customers.city,
    orders._loaded_at
from orders
inner join customers
    on orders.customer_id = customers.customer_id