-- Active subscriptions should have a valid MRR value.
-- stg_subscriptions nullifies the 99999 outlier, but those rows
-- may still have status = 'active'. If an active subscription
-- has null MRR, int_account_health will undercount total_mrr
-- for that account, and dim_account will show a revenue figure
-- that is too low. This test surfaces the 13 affected rows.
--
-- Configured as a warning because the outlier treatment is a
-- deliberate cleaning decision, not an unexpected failure.

{{ config(severity='warn') }}

select
    subscription_id,
    account_id,
    status,
    mrr
from {{ ref('stg_subscriptions') }}
where status = 'active'
  and mrr is null
