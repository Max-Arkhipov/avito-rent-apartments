{{ config(
    materialized='view',
    post_hook="
        INSERT INTO avito_dwh.ctl_file_load
        (dataset, file_date, file_name)
        VALUES (
            'rent_ads',
            toDate('{{ var('snapshot_date') }}'),
            concat('rent/', '{{ var('snapshot_date') }}', '.csv')
        )
    "
) }}

select
    id as ad_id,
    title,
    link,
    city,
    address,
    price as price_raw,
    date as published_raw,
    seller,
    count_ann as seller_stats,
    check_docs,
    parseDateTimeBestEffort(download_time) as download_time,
    now() as extracted_at
from s3(
    'http://minio:9000/avito/rent/{{ var("snapshot_date") }}.csv',
    'minio',
    'minio123',
    'CSVWithNames',
    'id String, title String, link String, city String, address String, price String, date String, seller String, count_ann String, check_docs String, download_time String'
)
SETTINGS format_csv_delimiter = ';'
