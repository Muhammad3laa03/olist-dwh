with date_spine as (
    select generate_series(
        '2016-01-01'::date,
        '2018-12-31'::date,
        interval '1 day'
    )::date as date_day
)

select
    date_day,
    extract(year    from date_day)::int as year,
    extract(month   from date_day)::int as month,
    extract(quarter from date_day)::int as quarter,
    extract(day     from date_day)::int as day_of_month,
    extract(dow     from date_day)::int as day_of_week,
    to_char(date_day, 'Day')            as day_name,
    to_char(date_day, 'Month')          as month_name,
    date_trunc('month', date_day)::date as month_start
from date_spine
