with date_spine as (
    select
        dateadd(day, seq4(), '2022-01-01')::date as full_date
    from table(generator(rowcount => 1461))
)

select
    to_number(to_char(full_date, 'YYYYMMDD')) as date_key,
    full_date,
    year(full_date) as year,
    quarter(full_date) as quarter,
    month(full_date) as month_num,
    to_char(full_date, 'MMMM') as month_name,
    dayofweekiso(full_date) as day_of_week,
    dayofweekiso(full_date) >= 6 as is_weekend
from date_spine
