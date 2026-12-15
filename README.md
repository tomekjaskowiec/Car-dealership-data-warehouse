<div align="center">

# 🚗 Car Sales Data Warehouse

**End-to-end data warehouse in PostgreSQL: CSV → staging → 3NF (Inmon) → star schema (Kimball) → Power BI**

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![PL/pgSQL](https://img.shields.io/badge/PL%2FpgSQL-336791?logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?logo=powerbi&logoColor=black)
![Inmon](https://img.shields.io/badge/Inmon-3NF%20core-2ea44f)
![Kimball](https://img.shields.io/badge/Kimball-star%20schema-8957e5)
![DQ tests](https://img.shields.io/badge/DQ%20tests-13-orange)

</div>

<p align="center">
  <img src="docs/power_bi/images/dashboard_sales_overview.png" alt="Sales performance dashboard" width="850">
</p>

## 📌 About

A data warehouse for **No Limit Cars**, a used-car dealer selling in the USA, Canada and Mexico through offline and online channels.
Two CSV extracts (offline and online sales) are loaded into PostgreSQL, cleaned, normalised into a 3NF core layer (Inmon)
and exposed as a dimensional model (Kimball) that feeds a three-page Power BI report.

**Highlights**

- 🧱 **Layered architecture**: staging (`sa_sales`, `cl_sales`) → 3NF (`bl_3nf`) → dimensional model (`bl_dm`)
- 🔁 **Incremental, repeatable loads** driven by PL/pgSQL procedures with a single master procedure per layer
- 🕰️ **SCD Type 2** for customers, employees and dealers (3NF and DM)
- 🗂️ **Partitioned fact table** `fct_sales_dd` (range partitioning by `transaction_dt`, managed by procedures)
- 🪵 **Central logging** of every load step in `cl_sales.log_table`
- 🧪 **13 SQL data quality tests** (normalisation, business keys, SCD, referential integrity, 3NF→DM reconciliation)
- 🔐 **Role model**: `owner`, `worker`, `reader` with per-schema privileges

## 🏗️ Architecture

```mermaid
flowchart LR
    subgraph SRC["Sources"]
        S1[("car_sales_offline.csv")]
        S2[("car_sales_online.csv")]
    end

    subgraph STG["Staging"]
        E["ext_* foreign tables<br/>file_fdw"]
        SA["sa_sales.src_*<br/>raw copy"]
        CL["cl_sales<br/>base_norm → base_dedup"]
    end

    subgraph CORE["bl_3nf  (Inmon)"]
        N["ce_* tables<br/>3NF + SCD2"]
    end

    subgraph DM["bl_dm  (Kimball)"]
        D["dim_* tables"]
        F["fct_sales_dd<br/>partitioned"]
    end

    PBI["Power BI<br/>3-page report"]

    S1 --> E
    S2 --> E
    E --> SA --> CL --> N --> D --> F --> PBI
```

| Layer | Schema | What happens there |
|---|---|---|
| Source | `ext_*` (file_fdw) | CSV files exposed as foreign tables |
| Staging | `sa_sales` | untouched copy of source rows (`src_car_sales_offline`, `src_car_sales_online`) |
| Cleansing | `cl_sales` | trimming, lower-casing, unification of both sources, deduplication (`cl_sales_base_norm` → `cl_sales_base_dedup`), normalisation functions, logger, load procedures |
| Core | `bl_3nf` | normalised model (countries → states → cities → postal codes → addresses, brands → models → cars, payment methods, sales channels, SCD2 customers / employees / dealers, sales) |
| Presentation | `bl_dm` | star schema: dimensions and the partitioned fact table |

Unknown values are never `NULL`: every table has a default row (`-1`, `'n.a.'`, `1900-01-01`) that facts fall back to.

## 🧩 Data model

### Dimensional model (Kimball)

Grain of the fact table: **one row per car sale transaction**.

```mermaid
erDiagram
    DIM_TIME_DAY      ||--o{ FCT_SALES_DD : "transaction_dt"
    DIM_CUSTOMERS_SCD ||--o{ FCT_SALES_DD : "customer_surr_id"
    DIM_EMPLOYEES_SCD ||--o{ FCT_SALES_DD : "employee_surr_id"
    DIM_DEALERS_SCD   ||--o{ FCT_SALES_DD : "dealer_surr_id"
    DIM_PAYMENTS      ||--o{ FCT_SALES_DD : "payment_surr_id"
    DIM_CARS          ||--o{ FCT_SALES_DD : "car_surr_id"

    FCT_SALES_DD {
        int sale_id PK
        date transaction_dt PK
        text transaction_src_id
        numeric reduction_percent
        numeric commission_rate
        numeric commission_earned
        numeric income
        int customer_surr_id FK
        int employee_surr_id FK
        int payment_surr_id FK
        int dealer_surr_id FK
        int car_surr_id FK
    }
    DIM_TIME_DAY {
        date transaction_dt PK
        int day_of_week_number
        bool weekend_flag
        int week_number
        int month_value
        int quarter_value
        int year_value
    }
    DIM_CUSTOMERS_SCD {
        int customer_surr_id PK
        text customer_src_id
        text customer_name_surname
        text customer_country
        text customer_city
        bool is_active
        date start_dt
        date end_dt
    }
    DIM_EMPLOYEES_SCD {
        int employee_surr_id PK
        text employee_src_id
        text employee_name_surname
        bool is_active
        date start_dt
        date end_dt
    }
    DIM_DEALERS_SCD {
        int dealer_surr_id PK
        text dealer_src_id
        text dealer_name
        bool is_active
        date start_dt
        date end_dt
    }
    DIM_PAYMENTS {
        int payment_surr_id PK
        text payment_method_name
        text sales_channel_name
    }
    DIM_CARS {
        int car_surr_id PK
        text car_brand
        text car_model
        int car_year
        numeric price
    }
```

### 3NF core (Inmon)

```mermaid
erDiagram
    CE_COUNTRIES ||--o{ CE_STATES : has
    CE_STATES ||--o{ CE_CITIES : has
    CE_CITIES ||--o{ CE_POSTAL_CODES : has
    CE_POSTAL_CODES ||--o{ CE_ADDRESS : has
    CE_ADDRESS ||--o{ CE_CUSTOMERS_SCD : lives_at
    CE_BRANDS ||--o{ CE_MODELS : has
    CE_MODELS ||--o{ CE_CARS : has

    CE_CUSTOMERS_SCD ||--o{ CE_SALES : buys
    CE_EMPLOYEES_SCD ||--o{ CE_SALES : sells
    CE_DEALERS_SCD ||--o{ CE_SALES : "sold at"
    CE_PAYMENT_METHODS ||--o{ CE_SALES : "paid with"
    CE_SALES_CHANNELS ||--o{ CE_SALES : "sold via"
    CE_CARS ||--o{ CE_SALES : sold
```

Every table carries `source_system`, `source_entity` and `ta_insert_dt` / `ta_update_dt` technical columns, and SCD2 tables enforce
non-overlapping validity (`start_dt`, `end_dt`, `is_active`) through check constraints.

## ⚙️ ETL

Everything runs inside the database. Python only executes SQL files in order.

```mermaid
flowchart TD
    M["master_script_inserts.sql"] --> M3["cl_sales.load_3nf_master()"]
    M --> MD["cl_sales.load_dm_master()"]

    M3 --> A["payment methods, sales channels"]
    A --> B["countries → states → cities → postal codes → addresses"]
    B --> C["customers SCD2"]
    C --> D["brands → models → cars"]
    D --> E["dealers SCD2, employees SCD2"]
    E --> F["sales"]

    MD --> G["dim_time_day"]
    G --> H["dim_payments, dim_cars"]
    H --> I["dim_customers / dealers / employees SCD2"]
    I --> J["fct_sales_dd (partitions)"]
```

- **Normalisation functions** (`cl_*_norm()`) trim values, replace empty strings with defaults and deduplicate with `DISTINCT`.
- **Load procedures** are idempotent: re-running them does not duplicate rows (`ON CONFLICT` / existence checks), SCD2 procedures close the
  old version and insert a new one when attributes change.
- **Fail fast**: each master procedure aborts on the first error.
- **Logging**: every procedure writes success/failure, timestamp and message to `cl_sales.log_table`.
- **Partitioning**: `cl_sales.partitioning()` creates monthly partitions of `fct_sales_dd`, attaches the latest three months and detaches older ones.

## 🧪 Data quality

13 tests in [`dq_checks/tests`](dq_checks/tests), each raising `<CODE>: FAIL` as an exception or `<CODE>: SUCCESS` as a notice.
Full list with severities: [`docs/data_quality/test_catalog.md`](docs/data_quality/test_catalog.md).

| Area | Tests | Checks |
|---|---|---|
| Normalisation | N1–N3 | trimming, deduplication, `car_src_id` construction, default values for missing data |
| 3NF quality | TD1–TD2 | business key uniqueness, valid car prices |
| 3NF SCD | TSCD1–TSCD3 | no overlapping periods, one active record per key, valid dates and flags |
| 3NF integration | TI1–TI3 | referential integrity of sales to customers, cars and other dimensions |
| DM | RD1, DD1 | 3NF → DM reconciliation, fact business key uniqueness |

## 📊 Power BI report

Three pages: **Sales performance overview**, **Vehicles and customers**, **Employees and dealers**.
Report description: [`docs/power_bi/report_description.md`](docs/power_bi/report_description.md). The `.pbix` file lives in [`power_bi/`](power_bi) (Git LFS).

<p align="center">
  <img src="docs/power_bi/images/dashboard_vehicles_customers.png" alt="Vehicles and customers page" width="850">
</p>

## 🚀 Quick start

**Requirements:** PostgreSQL with the `file_fdw` extension (part of `contrib`) and Python 3 with `psycopg2`.

```bash
# 1. create an empty database (name configurable via PGDATABASE, default: setup_test)
createdb setup_test

# 2. install the Python dependency
pip install -r requirements.txt

# 3. put car_sales_offline.csv and car_sales_online.csv in ../Car Sales (or set CAR_SALES_DIR)
#    then create all objects and run the first load
python etl_pipeline/run_sql.py setup --configure-csv

# 4. run the data quality tests
python etl_pipeline/run_tests.py

# 5. later: load only new rows (insert them into cl_sales.cl_sales_base_dedup first)
python etl_pipeline/run_sql.py incremental
```

Connection settings come from `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD` (defaults: `localhost`, `5432`, `setup_test`, `postgres`, `postgres`).

> `file_fdw` reads files on the **database server**, so the CSV files must be reachable by the PostgreSQL process and the role needs superuser or `pg_read_server_files`.
> The source CSV files are not included in this repository.

More details: [`etl_pipeline/README.md`](etl_pipeline/README.md), [`dq_checks/README.md`](dq_checks/README.md).

## 📁 Project structure

```text
.
├── dwh_design/
│   ├── staging/          schemas, source tables, roles, indexes
│   ├── 3nf/              DDL, default rows
│   └── dm/               DDL, default rows
├── etl_pipeline/
│   ├── bl_3nf/           normalisation functions, staging → 3NF procedures, logger, master
│   ├── bl_dm/            3NF → DM procedures, master
│   ├── fct_load_dm/      fact table partition management
│   ├── common.py         DB config and SQL runner
│   ├── run_sql.py        setup / incremental load
│   └── run_tests.py      DQ test runner
├── dq_checks/tests/      SQL data quality tests
├── power_bi/             report.pbix (Git LFS)
└── docs/                 business template, architecture diagrams, DQ test catalog, report description
```

## 📚 Documentation

- [Business template](docs/architecture/business_template.md): business background, datasets, grain, dimensions and facts
- [Staging layer](docs/architecture/staging_layer.md)
- Architecture diagrams: [data flow](docs/architecture/dfd_schema.jpg), [layers](docs/architecture/logical_scheme.png)
- [DQ test catalog](docs/data_quality/test_catalog.md)
- [Power BI report description](docs/power_bi/report_description.md)
