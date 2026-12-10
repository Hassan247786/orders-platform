select * from {{ ref('stg_orders') }}
where email like '%@test.com'
