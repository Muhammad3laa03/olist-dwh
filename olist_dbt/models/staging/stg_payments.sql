with source as (
    select * from {{ source('raw', 'olist_order_payments_dataset') }}
)

select
    order_id,
    payment_sequential::int         as payment_seq,
    payment_type,
    payment_installments::int       as installments,
    payment_value::numeric(10,2)    as payment_value
from source
