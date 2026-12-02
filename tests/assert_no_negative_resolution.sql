-- Resolution hours should never be negative. A negative value means
-- closed_at is before opened_at, which is a source data error that
-- would pull down average resolution time for that account.

select
    ticket_id,
    opened_at,
    closed_at,
    resolution_hours
from {{ ref('fct_tickets') }}
where resolution_hours < 0
