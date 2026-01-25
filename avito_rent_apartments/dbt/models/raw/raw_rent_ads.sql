{{ config(
    materialized='incremental',
    unique_key='ad_id'
) }}

with new_data as (
    select
        ad_id,
        title,
        link,
        city,
        address,
        toInt32OrZero(arrayStringConcat(extractAllGroupsHorizontal(price_raw, '(\d+)')[1], '')) as price,
        'month' as price_period,
        published_raw as published_date,
        seller,
        1 as seller_verified,
        '{{ var("snapshot_date") }}'::Date as snapshot_date,
        now() as loaded_at
    from {{ ref('stg_rent_ads') }}
)

select * from new_data

{% if is_incremental() %}
  where snapshot_date > (select max(snapshot_date) from {{ this }})
{% endif %}
