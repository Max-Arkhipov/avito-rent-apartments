{{ config(materialized='table') }}

with ranked as (
    select
        *,
        row_number() over (partition by ad_id order by loaded_at desc) as rn
    from {{ ref('raw_rent_ads') }}
)

select
    generateUUIDv4() as flat_sk,
    ad_id,
    title,
    address,
    city,
    seller,
    seller_verified,
    loaded_at as valid_from,
    toDateTime('9999-12-31') as valid_to,
    1 as is_current,
    loaded_at
from ranked
where rn = 1
