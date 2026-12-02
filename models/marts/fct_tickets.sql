with enriched as (
    select * from {{ ref('int_tickets_enriched') }}
),

dates as (
    select date_key, full_date
    from {{ ref('dim_date') }}
)

select
    e.ticket_id,
    e.account_id,
    d_open.date_key as opened_date_key,
    coalesce(d_close.date_key, 0) as closed_date_key,
    e.opened_at,
    e.closed_at,
    e.priority,
    e.category,
    e.status,
    e.resolution_hours,
    e.company_name,
    e.industry,
    e.region,
    e.updated_at
from enriched e
left join dates d_open
    on e.opened_at::date = d_open.full_date
left join dates d_close
    on e.closed_at::date = d_close.full_date
