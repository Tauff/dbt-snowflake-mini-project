{{ config(materialized='table') }}

select
    customer_id,
    customer_name,
    city,
    count(*) as total_orders,
    sum(case when status = 'completed' then amount else 0 end) as completed_revenue,
    max(order_date) as last_order_date
from {{ ref('fct_orders') }}
group by customer_id, customer_name, city