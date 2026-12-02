with accounts as (
    select * from {{ ref('stg_accounts') }}
),

health as (
    select * from {{ ref('int_account_health') }}
)

select
    a.account_id,
    a.company_name,
    a.industry,
    a.region,
    a.signup_date,
    h.subscription_count,
    h.active_subscriptions,
    h.total_mrr,
    h.unpriced_active_subscriptions,
    h.user_count,
    h.admin_count,
    h.ticket_count,
    h.open_tickets,
    h.avg_resolution_hours,
    a.updated_at
from accounts a
left join health h on a.account_id = h.account_id
