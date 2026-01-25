{{ config(materialized='table') }}

select
    ad_id,
    snapshot_date,
    price,
    price_period,
    city,
    loaded_at
from {{ ref('raw_rent_ads') }}
