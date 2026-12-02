-- Business rule: every ticket must be counted against exactly one account.
-- The sum of dim_account.ticket_count must equal the number of rows in
-- fct_tickets. If int_account_health drops accounts (for example by
-- starting from subscriptions instead of accounts), their tickets vanish
-- from account-level reporting, and "tickets per account" no longer adds
-- up to total ticket volume. Returns one row if the totals differ.

with fact as (
    select count(*) as n from {{ ref('fct_tickets') }}
),

dim as (
    select coalesce(sum(ticket_count), 0) as n from {{ ref('dim_account') }}
)

select
    fact.n as fct_ticket_count,
    dim.n  as dim_account_ticket_count
from fact
cross join dim
where fact.n <> dim.n
