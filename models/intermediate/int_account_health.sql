with accounts as (
    select account_id from {{ ref('stg_accounts') }}
),

subscriptions as (
    select * from {{ ref('stg_subscriptions') }}
),

users as (
    select * from {{ ref('stg_users') }}
),

tickets as (
    select * from {{ ref('stg_tickets') }}
),

sub_agg as (
    select
        account_id,
        count(*) as subscription_count,
        sum(case when status = 'active' then 1 else 0 end)
            as active_subscriptions,
        sum(case when status = 'active' then mrr end) as total_mrr,
        sum(case when status = 'active' and is_mrr_outlier then 1 else 0 end)
            as unpriced_active_subscriptions,
        max(started_at) as latest_subscription_start
    from subscriptions
    group by account_id
),

user_agg as (
    select
        account_id,
        count(*) as user_count,
        sum(case when role = 'admin' then 1 else 0 end) as admin_count,
        max(last_login) as latest_login
    from users
    group by account_id
),

ticket_agg as (
    select
        account_id,
        count(*) as ticket_count,
        sum(case when status = 'open' then 1 else 0 end) as open_tickets,
        avg(case
            when closed_at is not null
            then datediff('hour', opened_at, closed_at)
        end) as avg_resolution_hours
    from tickets
    group by account_id
)

select
    a.account_id,
    coalesce(s.subscription_count, 0)            as subscription_count,
    coalesce(s.active_subscriptions, 0)          as active_subscriptions,
    coalesce(s.total_mrr, 0)                     as total_mrr,
    coalesce(s.unpriced_active_subscriptions, 0) as unpriced_active_subscriptions,
    s.latest_subscription_start,
    coalesce(u.user_count, 0)                    as user_count,
    coalesce(u.admin_count, 0)                   as admin_count,
    u.latest_login,
    coalesce(t.ticket_count, 0)                  as ticket_count,
    coalesce(t.open_tickets, 0)                  as open_tickets,
    round(t.avg_resolution_hours, 1)             as avg_resolution_hours
from accounts a
left join sub_agg s    on a.account_id = s.account_id
left join user_agg u   on a.account_id = u.account_id
left join ticket_agg t on a.account_id = t.account_id
