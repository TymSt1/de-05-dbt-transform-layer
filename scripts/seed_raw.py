"""
Seed script: loads CSV files into the raw layer of the warehouse.
dbt handles everything downstream (staging → intermediate → marts).

Usage:
    python scripts/seed_raw.py
"""

import os
import csv
import psycopg2
from pathlib import Path


def get_connection():
    """Connect to the warehouse using environment variables or defaults."""
    return psycopg2.connect(
        host=os.getenv("DWH_HOST", "localhost"),
        port=os.getenv("DWH_PORT", "5433"),
        user=os.getenv("DWH_USER", "stockdb_user"),
        password=os.getenv("DWH_PASSWORD", "stockdb_pass"),
        dbname=os.getenv("DWH_DB", "stock_analytics"),
    )


def load_stock_prices(cursor, data_dir: Path):
    """Load all stock price CSVs into raw.stock_prices."""
    cursor.execute("TRUNCATE TABLE raw.stock_prices RESTART IDENTITY;")

    csv_files = sorted(data_dir.glob("*.csv"))
    # Exclude metadata file
    csv_files = [f for f in csv_files if f.name != "stock_metadata.csv"]

    total_rows = 0
    for csv_file in csv_files:
        with open(csv_file, "r", encoding="utf-8") as f:
            reader = csv.DictReader(f)
            rows = 0
            for row in reader:
                cursor.execute(
                    """
                    INSERT INTO raw.stock_prices
                        (date, symbol, name, sector, open, high, low, close, volume)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                    """,
                    (
                        row.get("date", ""),
                        row.get("symbol", ""),
                        row.get("name", ""),
                        row.get("sector", ""),
                        row.get("open", ""),
                        row.get("high", ""),
                        row.get("low", ""),
                        row.get("close", ""),
                        row.get("volume", ""),
                    ),
                )
                rows += 1
            total_rows += rows
            print(f"  {csv_file.name}: {rows} rows")

    return total_rows


def load_stock_metadata(cursor, data_dir: Path):
    """Load stock_metadata.csv into raw.stock_metadata."""
    cursor.execute("TRUNCATE TABLE raw.stock_metadata RESTART IDENTITY;")

    metadata_file = data_dir / "stock_metadata.csv"
    if not metadata_file.exists():
        print("  stock_metadata.csv not found — skipping")
        return 0

    with open(metadata_file, "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = 0
        for row in reader:
            cursor.execute(
                """
                INSERT INTO raw.stock_metadata
                    (symbol, name, sector, market_cap_billions, currency)
                VALUES (%s, %s, %s, %s, %s)
                """,
                (
                    row.get("symbol", ""),
                    row.get("name", ""),
                    row.get("sector", ""),
                    row.get("market_cap_billions", ""),
                    row.get("currency", ""),
                ),
            )
            rows += 1

    print(f"  stock_metadata.csv: {rows} rows")
    return rows


def main():
    data_dir = Path(__file__).parent.parent / "data" / "raw"

    if not data_dir.exists():
        print(f"ERROR: Data directory not found: {data_dir}")
        return

    print("Connecting to warehouse...")
    conn = get_connection()
    cursor = conn.cursor()

    try:
        print("\nLoading stock prices:")
        price_rows = load_stock_prices(cursor, data_dir)

        print("\nLoading metadata:")
        meta_rows = load_stock_metadata(cursor, data_dir)

        conn.commit()
        print(f"\nDone! Loaded {price_rows} price rows + {meta_rows} metadata rows into raw layer.")

    except Exception as e:
        conn.rollback()
        print(f"\nERROR: {e}")
        raise
    finally:
        cursor.close()
        conn.close()


if __name__ == "__main__":
    main()