with tickets as (
    select * from {{ ref('stg_tickets') }}
),

accounts as (
    select * from {{ ref('stg_accounts') }}
)

select
    t.ticket_id,
    t.account_id,
    a.company_name,
    a.industry,
    a.region,
    t.opened_at,
    t.closed_at,
    t.priority,
    t.category,
    t.status,
    case
        when t.closed_at is not null
        then datediff('hour', t.opened_at, t.closed_at)
        else null
    end as resolution_hours,
    t.updated_at
from tickets t
left join accounts a
    on t.account_id = a.account_id
