# avito-rent-apartments

## Setup

Для запуска проекта необходимо подготовить окружение и зависимости.

1.  Клонируем репозиторий

        git clone https://github.com/Max-Arkhipov/avito-rent-apartments

2.  Задаем виртуальное окружение

        conda create -n <имя_окружения> python=3.12

3.  Установка зависимостей через uv

        uv sync --locked

4.  Запуск docker-compose

        docker-compose up -d

5.  Загружаем файл в Minio бакет/папка/2025-12-26.csv

        airflow/rent/2025-12-26.csv

6.  Настройка AirFlow (Admin -> Connections)

    Conn ID: minio_conn Type: Amazon Web Services Access key: minio Secret key:
    minio123

Доступ к AirFlow: http://127.0.0.1:8080￼

## Как работает

1. Файлы лежат в s3, Airflow проверяет их наличие и запускает dbt
2. STAGE - копирует данные в таблицу `stg_rent_ads`без изменений, перезаписывает
   после каждого импорта, вносит сведения о загрузке в таблицу `ctl_file_load`
3. RAW - сохраняет только уникальные записи, обрабатывает поле с ценами
   добавляет сведения в таблицу `raw_rent_ads`
4. ODS_DIM - записывает сведения в таблицу `ods_dim_flat_scd2` - Cправочник
   квартир с поддержкой логики SCD2 (отслеживание удаленных объявлений)
5. ODS_FACT - записывает сведения в таблицу `ods_fact_rent_price` - История
   изменения цен
6. MART_AVG - записывает сведения в таблицу `mart_avg_price_city` - Витрина
   средних цен по городам
