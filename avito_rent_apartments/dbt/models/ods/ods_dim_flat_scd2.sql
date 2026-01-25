{{ config(
    materialized='incremental',
    unique_key='ad_id',
    incremental_strategy='delete+insert'
) }}

WITH current_snapshot AS (
    -- Берем самый свежий снимок из загруженных
    SELECT *
    FROM {{ ref('raw_rent_ads') }}
    WHERE snapshot_date = (SELECT MAX(snapshot_date) FROM {{ ref('raw_rent_ads') }})
),

existing_data AS (
    -- Берем то, что уже лежит в нашем справочнике
    SELECT * FROM {{ this }}
)

-- 1. Новые или обновленные записи (из текущего снимка)
SELECT
    generateUUIDv4() as flat_sk,
    ad_id,
    title,
    address,
    city,
    seller,
    1 as is_current,
    loaded_at as valid_from,
    toDateTime('9999-12-31') as valid_to
FROM current_snapshot

UNION ALL

-- 2. Записи, которые были в базе, но исчезли из снимка (помечаем неактивными)
SELECT
    flat_sk,
    ad_id,
    title,
    address,
    city,
    seller,
    0 as is_current,  -- Становится неактивным
    valid_from,
    now() as valid_to -- Ставим дату "закрытия"
FROM existing_data
WHERE is_current = 1
  AND ad_id NOT IN (SELECT ad_id FROM current_snapshot)
