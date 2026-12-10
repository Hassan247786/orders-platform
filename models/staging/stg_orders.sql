with source_orders as (
    select * from {{ source('shop', 'raw_orders') }}
),
filtered_orders as (
    select * from source_orders
    where email is null or email not like '%@test.com'
),
ranked_orders as (
    select *, row_number() over (
        partition by order_id order by updated_at desc
    ) as version_rank
    from filtered_orders
)
select
    order_id,
    customer_id,
    email,
    order_ts,
    cast(order_ts as date) as order_date,
    amount_pence,
    cast(amount_pence / 100.0 as decimal(18, 2)) as amount_gbp,
    updated_at
from ranked_orders
where version_rank = 1
