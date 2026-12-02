with source as (
    select * from {{ source('clouddesk_raw', 'mp2_tickets') }}
)

select
    ticket_id,
    account_id,
    opened_at::timestamp_ntz as opened_at,
    closed_at::timestamp_ntz as closed_at,
    case
        when lower(trim(priority)) = 'urgent' then 'critical'
        else lower(trim(priority))
    end as priority,
    initcap(trim(category)) as category,
    lower(trim(status)) as status,
    updated_at::timestamp_ntz as updated_at
from source
