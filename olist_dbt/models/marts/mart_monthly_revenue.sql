with items as (
    select * from {{ ref('fct_order_items') }}
),

products as (
    select * from {{ ref('dim_products') }}
),

dates as (
    select * from {{ ref('dim_dates') }}
)

select
    d.month_start,
    d.year,
    d.month,
    p.category_name_en                     as category,
    count(distinct i.order_id)             as orders,
    count(*)                               as items,
    sum(i.item_total)::numeric(14,2)       as revenue
from items i
left join products p using (product_id)
left join dates d on d.date_day = i.purchase_date
where i.order_status not in ('canceled', 'unavailable')
group by 1, 2, 3, 4
