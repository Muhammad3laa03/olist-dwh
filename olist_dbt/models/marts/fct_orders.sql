with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
)

select
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    o.order_status,
    o.purchased_at::date                    as purchase_date,
    o.purchased_at,
    o.delivered_customer_at,
    o.estimated_delivery_at,
    case when o.order_status = 'delivered' then 1 else 0 end as is_delivered,
    case
        when o.delivered_customer_at is not null
         and o.estimated_delivery_at is not null
        then (o.delivered_customer_at > o.estimated_delivery_at)::int
    end                                     as is_late
from orders o
left join customers c using (customer_id)
