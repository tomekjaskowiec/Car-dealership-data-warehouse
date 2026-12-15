-- Prototype of the time dimension generator (2022-05-01 .. 2023-05-01).
-- Not part of the automated setup; the production version lives in
-- cl_sales.dim_time_day() (see etl_pipeline/bl_dm).

CREATE TABLE "DIM_TIME_DAY" (
  "TRANSACTION_DT" date PRIMARY KEY,
  "DAY_OF_WEEK_NUMBER" integer,
  "DAY_OF_WEEK_DESC" varchar,
  "WEEKEND_FLAG" bool,
  "WEEK_NUMBER" integer,
  "DAY_OF_MONTH_NUMBER" integer,
  "MONTH_VALUE" integer,
  "MONTH_DESC" varchar,
  "QUARTER_VALUE" integer,
  "QUARTER_DESC" varchar,
  "YEAR_VALUE" integer
);


INSERT INTO "DIM_TIME_DAY"
WITH cals AS (
    SELECT
        dt::date AS transaction_dt,
        ((row_number() OVER () + 5) % 7) + 1 AS day_of_week_number,
        extract(DAY FROM dt) AS day_of_month,
        extract(MONTH FROM dt) as month_value,
        extract(QUARTER FROM dt) as quarter,
        extract(YEAR FROM dt) as year,
        extract(WEEK FROM dt) as week_number
    FROM generate_series('2022-05-01'::date, '2023-05-01'::date, '1 day'::interval) AS dt)
    SELECT transaction_dt, day_of_week_number,
    --weekday description
            CASE
                WHEN day_of_week_number=1 THEN 'monday'
                WHEN day_of_week_number=2 THEN 'tuesday'
                WHEN day_of_week_number=3 THEN 'wednesday'
                WHEN day_of_week_number=4 THEN 'thursday'
                WHEN day_of_week_number=5 THEN 'friday'
                WHEN day_of_week_number=6 THEN 'saturday'
                WHEN day_of_week_number=7 THEN 'sunday'
            END AS day_of_week_desc,
    --weekend flag
           CASE
               WHEN day_of_week_number > 5 THEN TRUE ELSE FALSE
            END AS weekend_flag
    ,week_number, day_of_month, month_value,
     --month description
            CASE
                WHEN month_value=1 THEN 'january'
                WHEN month_value=2 THEN 'february'
                WHEN month_value=3 THEN 'march'
                WHEN month_value=4 THEN 'april'
                WHEN month_value=5 THEN 'may'
                WHEN month_value=6 THEN 'june'
                WHEN month_value=7 THEN 'july'
                WHEN month_value=8 THEN 'august'
                WHEN month_value=9 THEN 'september'
                WHEN month_value=10 THEN 'october'
                WHEN month_value=11 THEN 'november'
                WHEN month_value=12 THEN 'december'
            END AS month_desc,
            quarter,
            CASE
                WHEN quarter=1 THEN 'Q1'
                WHEN quarter=2 THEN 'Q2'
                WHEN quarter=3 THEN 'Q3'
                WHEN quarter=4 THEN 'Q4'
            END AS quarter_desc, year
FROM cals;
