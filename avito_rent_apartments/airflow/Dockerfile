FROM apache/airflow:2.10.4-python3.11

USER airflow
# RUN pip install dbt-core dbt-clickhouse
RUN pip install --no-cache-dir dbt-core dbt-clickhouse


ENV PATH="/home/airflow/.local/bin:$PATH"
