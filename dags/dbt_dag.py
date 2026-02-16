"""
Airflow DAG that orchestrates dbt runs.
Demonstrates how dbt integrates with Airflow in production.

Flow: seed raw data → dbt run → dbt test → generate docs
If tests fail, the pipeline stops — this is a data quality gate.

NOTE: This DAG is a reference implementation. To use it:
1. Install dbt-postgres in the Airflow container
2. Mount the stock_analytics/ dbt project into the container
3. Add profiles.yml with the correct warehouse connection
"""

from datetime import datetime, timedelta
from airflow.decorators import dag, task
from airflow.operators.bash import BashOperator


# ── dbt command config ────────────────────────────────────────
DBT_PROJECT_DIR = "/opt/airflow/dbt/stock_analytics"
DBT_PROFILES_DIR = "/opt/airflow/dbt/stock_analytics"
DBT_BASE_CMD = f"cd {DBT_PROJECT_DIR} && dbt"
DBT_FLAGS = f"--profiles-dir {DBT_PROFILES_DIR}"


@dag(
    dag_id="dbt_stock_analytics",
    description="Orchestrates dbt: run models → test → generate docs",
    schedule="@daily",
    start_date=datetime(2024, 1, 1),
    catchup=False,
    default_args={
        "owner": "data-engineering",
        "retries": 1,
        "retry_delay": timedelta(minutes=5),
    },
    tags=["dbt", "stock-analytics"],
)
def dbt_stock_analytics():

    # ── Step 1: Seed raw data ─────────────────────────────────
    @task
    def seed_raw_data():
        """Load CSVs into the raw layer (same as scripts/seed_raw.py)."""
        import subprocess
        result = subprocess.run(
            ["python", "/opt/airflow/scripts/seed_raw.py"],
            capture_output=True,
            text=True,
        )
        print(result.stdout)
        if result.returncode != 0:
            raise Exception(f"Seed failed: {result.stderr}")
        return "seeded"

    # ── Step 2: dbt run ───────────────────────────────────────
    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=f"{DBT_BASE_CMD} run {DBT_FLAGS}",
    )

    # ── Step 3: dbt test (quality gate) ───────────────────────
    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=f"{DBT_BASE_CMD} test {DBT_FLAGS}",
    )

    # ── Step 4: dbt docs ──────────────────────────────────────
    dbt_docs = BashOperator(
        task_id="dbt_docs_generate",
        bash_command=f"{DBT_BASE_CMD} docs generate {DBT_FLAGS}",
    )

    # ── Step 5: freshness check ───────────────────────────────
    dbt_freshness = BashOperator(
        task_id="dbt_source_freshness",
        bash_command=f"{DBT_BASE_CMD} source freshness {DBT_FLAGS}",
    )

    # ── Dependencies ──────────────────────────────────────────
    # Freshness check and seed run in parallel
    # Then dbt run → dbt test (quality gate) → generate docs
    seed = seed_raw_data()

    [seed, dbt_freshness] >> dbt_run >> dbt_test >> dbt_docs


dbt_stock_analytics()