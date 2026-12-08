-- A negative price would lower MRR silently, since every model reads the same value.

select
    subscription_id,
    monthly_price_eur
from {{ ref('stg_billing__subscriptions') }}
where monthly_price_eur < 0
