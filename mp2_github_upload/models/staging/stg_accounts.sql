with source as (
    select * from {{ source('clouddesk_raw', 'mp2_accounts') }}
)

select
    account_id,
    company_name,
    lower(trim(industry)) as industry,
    upper(trim(region)) as region,
    signup_date::date as signup_date,
    updated_at::timestamp_ntz as updated_at
from source
