with source as (
    select * from {{ source('clouddesk_raw', 'mp2_users') }}
)

select
    user_id,
    account_id,
    lower(trim(email)) as email,
    lower(trim(role)) as role,
    created_at::date as created_at,
    last_login::date as last_login,
    updated_at::timestamp_ntz as updated_at
from source
