with expected as (
    select order_date, count(*) as orders,
        cast(sum(amount_pence) / 100.0 as decimal(18, 2)) as revenue_gbp
    from {{ ref('stg_orders') }}
    group by order_date
)
select coalesce(e.order_date, f.order_date) as order_date
from expected e
full outer join {{ ref('fct_daily_revenue') }} f on e.order_date = f.order_date
where e.order_date is null or f.order_date is null
   or e.orders is distinct from f.orders
   or e.revenue_gbp is distinct from f.revenue_gbp
