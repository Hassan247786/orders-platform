select
    order_date,
    count(order_id) as orders,
    sum(amount_gbp) as revenue_gbp
from {{ ref('stg_orders') }}
group by order_date
