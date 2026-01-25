{{ config(materialized='table') }}

select
    city,
    snapshot_date,
    avg(price) as avg_price
from {{ ref('ods_fact_rent_price') }}
group by city, snapshot_date
