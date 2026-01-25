CREATE DATABASE IF NOT EXISTS avito_dwh;

USE avito_dwh;

-- =========================
-- CTL для загрузки из Minio
-- =========================
CREATE TABLE IF NOT EXISTS ctl_file_load (
    dataset String,
    file_date Date,
    file_name String,
    loaded_at DateTime DEFAULT now()
)
ENGINE = ReplacingMergeTree(loaded_at)
ORDER BY (dataset, file_date);

-- =========================
-- STG таблицы (почти 1:1 с Minio + extracted_at)
-- =========================
CREATE TABLE IF NOT EXISTS stg_rent_ads (
    ad_id String,
    title String,
    link String,
    city String,
    address String,
    price_raw String,
    published_raw String,
    seller String,
    seller_stats String,
    check_docs String,
    download_time DateTime,
    extracted_at DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (ad_id, extracted_at);

CREATE TABLE IF NOT EXISTS raw_rent_ads (
    ad_id String,
    title String,
    link String,
    city String,
    address String,

    price Int32,
    price_period String,

    published_date Date,
    seller String,
    seller_verified UInt8,

    snapshot_date Date,
    loaded_at DateTime DEFAULT now()
)
ENGINE = ReplacingMergeTree(loaded_at)
PARTITION BY snapshot_date
ORDER BY ad_id;

CREATE TABLE IF NOT EXISTS ods_dim_flat_scd2 (
    flat_sk UInt64,
    ad_id String,

    title String,
    address String,
    city String,
    seller String,
    seller_verified UInt8,

    valid_from DateTime,
    valid_to DateTime,
    is_current UInt8,

    loaded_at DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (ad_id, valid_from);

CREATE TABLE IF NOT EXISTS ods_fact_rent_price (
    ad_id String,
    snapshot_date Date,

    price Int32,
    price_period String,

    city String,

    loaded_at DateTime DEFAULT now()
)
ENGINE = MergeTree
PARTITION BY snapshot_date
ORDER BY (snapshot_date, ad_id);

CREATE TABLE IF NOT EXISTS mart_avg_price_city (
    city String,
    snapshot_date Date,
    avg_price Float64
)
ENGINE = MergeTree
ORDER BY (city, snapshot_date);
