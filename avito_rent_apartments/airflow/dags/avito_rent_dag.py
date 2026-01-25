from datetime import datetime

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.providers.amazon.aws.sensors.s3 import S3KeySensor

with DAG(
    dag_id="avito_rent_etl",
    start_date=datetime(2026, 1, 20),
    schedule_interval="@daily",
    catchup=False,
) as dag:
    wait_for_file = S3KeySensor(
        task_id="wait_for_avito_file",
        bucket_name="avito",
        bucket_key="rent/{{ ds }}.csv",
        aws_conn_id="minio_conn",
        poke_interval=60,
        timeout=60 * 60,
    )

    run_dbt = BashOperator(
        task_id="run_dbt",
        bash_command="""
        cd /opt/dbt &&
        dbt run --profiles-dir . --vars "snapshot_date: '{{ ds }}'" &&
        dbt test --profiles-dir . --vars "snapshot_date: '{{ ds }}'"
        """,
    )

    wait_for_file >> run_dbt
