"""Database setup and incremental load runner.

Usage:
    python run_sql.py setup [--configure-csv]
    python run_sql.py incremental
"""
import argparse
import os
import time
from pathlib import Path

from common import BASE_DIR, connect, run_file

# Location of the source CSV files (override with CAR_SALES_DIR).
SOURCE_DIR = Path(os.getenv("CAR_SALES_DIR", BASE_DIR.parent / "Car Sales"))
OFFLINE_CSV = SOURCE_DIR / "car_sales_offline.csv"
ONLINE_CSV = SOURCE_DIR / "car_sales_online.csv"

MASTER_SCRIPT = "etl_pipeline/master_script_inserts.sql"
SOURCE_TABLES_FILE = "dwh_design/staging/source_tables.sql"

# Paths hardcoded in source_tables.sql (replaced when --configure-csv is used).
DEFAULT_OFFLINE_PATH = "C:/PostgreSQL_imports/car_sales_offline.csv"
DEFAULT_ONLINE_PATH = "C:/PostgreSQL_imports/car_sales_online.csv"

SETUP_FILES = [
    # schemas
    "dwh_design/staging/schemas.sql",
    # source
    "dwh_design/staging/source_tables.sql",
    # DDL + default values: 3NF
    "dwh_design/3nf/ddl_3nf.sql",
    "dwh_design/3nf/dml_3nf_default_values.sql",
    # DDL + default values: DM
    "dwh_design/dm/ddl_dm.sql",
    "dwh_design/dm/dml_dm_default_values.sql",
    # logger
    "etl_pipeline/bl_3nf/logger.sql",
    # functions and procedures
    "etl_pipeline/bl_3nf/dml_3nf_functions.sql",
    "etl_pipeline/bl_3nf/dml_3nf_procedures.sql",
    "etl_pipeline/fct_load_dm/partitions.sql",
    "etl_pipeline/bl_dm/dml_dim_procedures.sql",
    # roles and indexes
    "dwh_design/staging/roles.sql",
    "dwh_design/staging/indexes.sql",
    # master procedures
    "etl_pipeline/bl_3nf/master_inserts_3nf.sql",
    "etl_pipeline/bl_dm/master_inserts_dm.sql",
    "dwh_design/staging/indexes_setup.sql",
]


def csv_replacements():
    """Map the default CSV paths in source_tables.sql to the files in CAR_SALES_DIR."""
    for csv_path in (OFFLINE_CSV, ONLINE_CSV):
        if not csv_path.exists():
            raise FileNotFoundError(f"Source file not found: {csv_path}")

    return {
        DEFAULT_OFFLINE_PATH: OFFLINE_CSV.resolve().as_posix(),
        DEFAULT_ONLINE_PATH: ONLINE_CSV.resolve().as_posix(),
    }


def setup_database(configure_csv=False):
    replacements = csv_replacements() if configure_csv else None
    conn = connect(autocommit=True)

    with conn.cursor() as cur:
        for file in SETUP_FILES:
            run_file(conn, cur, file,
                     replacements if file == SOURCE_TABLES_FILE else None)

        print("Data insert in progress")
        run_file(conn, cur, MASTER_SCRIPT)

    conn.close()
    print("Setup done, data inserted")


def incremental_load():
    start = time.perf_counter()
    conn = connect(autocommit=False)

    try:
        with conn.cursor() as cur:
            run_file(conn, cur, MASTER_SCRIPT)
        conn.commit()
        print("Incremental load done")

    except Exception as e:
        conn.rollback()
        print("Load failed")
        print(e)
        raise

    finally:
        conn.close()

    print(f"Elapsed time: {time.perf_counter() - start:.2f} seconds")


def main():
    parser = argparse.ArgumentParser(description="DWH setup and load runner")
    sub = parser.add_subparsers(dest="command", required=True)

    setup = sub.add_parser("setup", help="create schemas, objects and run the first load")
    setup.add_argument("--configure-csv", action="store_true",
                       help="read the CSV files from CAR_SALES_DIR instead of the paths hardcoded in source_tables.sql")
    sub.add_parser("incremental", help="run staging -> 3NF -> DM inserts only")

    args = parser.parse_args()

    if args.command == "setup":
        setup_database(configure_csv=args.configure_csv)
    else:
        incremental_load()


if __name__ == "__main__":
    main()
