with items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
)

select
    i.order_id,
    i.item_seq,
    o.customer_id,
    i.product_id,
    i.seller_id,
    o.purchased_at::date                        as purchase_date,
    o.order_status,
    i.price,
    i.freight_value,
    i.price + i.freight_value                   as item_total
from items i
left join orders o using (order_id)
