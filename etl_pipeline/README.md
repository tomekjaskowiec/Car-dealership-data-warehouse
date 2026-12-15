# ETL pipeline

Loads data in two steps: `cl_sales` (staging) -> `bl_3nf` (3NF) -> `bl_dm` (dimensional model).

## Layout

```text
etl_pipeline/
├── common.py                    # DB config (env vars), connection, SQL file runner
├── run_sql.py                   # setup / incremental load
├── run_tests.py                 # DQ test runner
├── master_script_inserts.sql    # calls 3NF master, then DM master
├── bl_3nf/
│   ├── logger.sql               # log table + logger procedure
│   ├── dml_3nf_functions.sql    # normalization / deduplication functions
│   ├── dml_3nf_procedures.sql   # staging -> 3NF procedures
│   └── master_inserts_3nf.sql   # load_3nf_master
├── bl_dm/
│   ├── dml_dim_procedures.sql   # 3NF -> DM procedures
│   └── master_inserts_dm.sql    # load_dm_master
├── fct_load_dm/
│   └── partitions.sql           # fct_sales_dd partition management
└── docs/                        # load test descriptions
```

## Configuration

Connection settings come from environment variables (defaults in brackets):
`PGHOST` (localhost), `PGPORT` (5432), `PGDATABASE` (setup_test), `PGUSER` (postgres), `PGPASSWORD` (postgres).

Source CSV files (`car_sales_offline.csv`, `car_sales_online.csv`) are read from `CAR_SALES_DIR`
(default: `../Car Sales` next to the repository).

## Usage

First run: creates schemas, tables, procedures and loads data.

```bash
python run_sql.py setup
```

By default the CSV paths hardcoded in `dwh_design/staging/source_tables.sql` are used (`C:/PostgreSQL_imports/`).
Add `--configure-csv` to read the files from `CAR_SALES_DIR` instead.

Incremental load (staging -> 3NF and 3NF -> DM inserts only). Insert new rows into
`cl_sales.cl_sales_base_dedup` first, then:

```bash
python run_sql.py incremental
```

Data quality tests:

```bash
python run_tests.py
```
