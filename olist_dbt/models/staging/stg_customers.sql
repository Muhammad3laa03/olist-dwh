with source as (
    select * from {{ source('raw', 'olist_customers_dataset') }}
)

select
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix::int as zip_code_prefix,
    customer_city                 as city,
    customer_state                as state
from source
