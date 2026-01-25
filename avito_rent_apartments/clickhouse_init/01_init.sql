CREATE DATABASE IF NOT EXISTS rent_dwh;

USE rent_dwh;

-- =========================
-- CTL для загрузки из Minio
-- =========================
CREATE TABLE IF NOT EXISTS ctl_snapshot_load (
    process_name   String,
    snapshot_date  Date,
    source         String,
    rows_loaded    UInt64,
    loaded_at      DateTime DEFAULT now()
)
ENGINE = ReplacingMergeTree(loaded_at)
ORDER BY (process_name, snapshot_date);

-- =========================
-- STG таблицы (почти 1:1 с Minio + extracted_at)
-- =========================
CREATE TABLE IF NOT EXISTS stg_rent_ad (
    ad_id           String,
    title           String,
    link            String,
    city            String,
    address         String,
    price           String,
    docks           String,
    description     String,
    ad_date_raw     String,
    seller          String,
    seller_stats    String,
    check_docs      String,
    house_type      String,
    downloaded_at   DateTime,
    region          String,
    extracted_at    DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (ad_id, extracted_at);
