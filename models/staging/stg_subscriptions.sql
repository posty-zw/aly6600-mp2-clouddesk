with source as (
    select * from {{ source('clouddesk_raw', 'mp2_subscriptions') }}
)

select
    subscription_id,
    account_id,
    initcap(trim(plan)) as plan,
    seats,
    case
        when mrr = 99999 then null
        else mrr
    end as mrr,
    mrr = 99999 as is_mrr_outlier,
    lower(trim(status)) as status,
    started_at::date as started_at,
    updated_at::timestamp_ntz as updated_at
from source
