-- Staging layer: external tables (file_fdw), sa_sales source tables,
-- cl_sales normalized and deduplicated base tables.
-- NOTE: the CSV paths below are replaced by run_sql.py when run with --configure-csv.

BEGIN;


CREATE EXTENSION IF NOT EXISTS file_fdw;


CREATE SERVER IF NOT EXISTS source_server
FOREIGN DATA WRAPPER file_fdw;


CREATE FOREIGN TABLE IF NOT EXISTS ext_car_sales_offline (
    id text,
    date_of_transaction text,
    employee_id text,
    employee text,
    customer_name_and_surname text,
    customer_country text,
    customer_state text,
    customer_postal_code text,
    customer_city text,
    customer_street_name text,
    customer_building_number text,
    customer_telephone_number text,
    customer_email text,
    brand text,
    car_model text,
    car_year text,
    car_price text,
    commission_rate text,
    commission_earned text,
    payment_method text,
    sales_channel text,
    car_dealer_name text
)
SERVER source_server
OPTIONS (
    filename 'C:/PostgreSQL_imports/car_sales_offline.csv',
    format 'csv',header 'true',delimiter ';'
);


CREATE FOREIGN TABLE  IF NOT EXISTS ext_car_sales_online (
    id text,
    date_of_transaction text,
    employee_id text,
    employee text,
    customer_name_and_surname text,
    customer_country text,
    customer_state text,
    customer_postal_code text,
    customer_city text,
    customer_street_name text,
    customer_building_number text,
    customer_telephone_number text,
    customer_email text,
    brand text,
    car_model text,
    car_year text,
    car_price text,
    reduction_percent text,
    income text,
    payment_method text,
    sales_channel text,
    car_dealer_name text
)
SERVER source_server
OPTIONS (
    filename 'C:/PostgreSQL_imports/car_sales_online.csv',format 'csv',
    header 'true',delimiter ';'
);


CREATE TABLE  IF NOT EXISTS sa_sales.src_car_sales_online (
    id text PRIMARY KEY NOT NULL,
    date_of_transaction text NOT NULL,

    employee_id text NOT NULL,
    employee text NOT NULL,

    customer_name_and_surname text,
    customer_country text ,
    customer_state text ,
    customer_postal_code text ,
    customer_city text ,
    customer_street_name text ,
    customer_building_number text ,
    customer_telephone_number text ,
    customer_email text ,

    brand text ,
    car_model text ,
    car_year text ,
    car_price text ,
    reduction_percent text ,
    income text ,

    payment_method text ,
    sales_channel text ,
    car_dealer_name text


);

CREATE  TABLE IF NOT EXISTS sa_sales.src_car_sales_offline (
    id text PRIMARY KEY ,
    date_of_transaction text ,

    employee_id text ,
    employee text ,

    customer_name_and_surname text ,
    customer_country text ,
    customer_state text ,
    customer_postal_code text ,
    customer_city text ,
    customer_street_name text ,
    customer_building_number text ,
    customer_telephone_number text ,
    customer_email text ,

    brand text ,
    car_model text ,
    car_year text ,
    car_price text ,
    commission_rate  text ,
    commission_earned text ,

    payment_method text ,
    sales_channel text ,
    car_dealer_name text


);


INSERT INTO sa_sales.src_car_sales_offline
SELECT * FROM ext_car_sales_offline
ON CONFLICT (id) DO NOTHING;


INSERT INTO sa_sales.src_car_sales_online
SELECT * FROM ext_car_sales_online
ON CONFLICT (id) DO NOTHING;


CREATE TABLE IF NOT EXISTS cl_sales.cl_sales_base_norm AS

SELECT
    'car_sales' AS source_system,
    'src_car_sales_offline' AS source_entity,

    TRIM(id) AS sale_src_id,
    TRIM(date_of_transaction) AS date_of_transaction,

    LOWER(TRIM(employee_id)) AS employee_src_id,
    LOWER(TRIM(employee)) AS employee_full_name,

    LOWER(TRIM(customer_name_and_surname)) AS customer_full_name,
    LOWER(TRIM(customer_country)) AS customer_country,
    LOWER(TRIM(customer_state)) AS customer_state,
    LOWER(TRIM(customer_postal_code)) AS customer_postal_code,
    LOWER(TRIM(customer_city)) AS customer_city,
    LOWER(TRIM(customer_street_name)) AS customer_street_name,
    LOWER(TRIM(customer_building_number)) AS customer_building_number,
    REPLACE(TRIM(customer_telephone_number), ' ', '') AS customer_telephone_number,
    LOWER(TRIM(customer_email)) AS customer_email,

    LOWER(TRIM(brand)) AS brand,
    LOWER(TRIM(car_model)) AS car_model,
    TRIM(car_year) AS car_year,
    TRIM(car_price) AS car_price,

    NULL::text AS reduction_percent,
    NULL::text AS income,

    TRIM(commission_rate) AS commission_rate,
    TRIM(commission_earned) AS commission_earned,

    LOWER(TRIM(payment_method)) AS payment_method,
    LOWER(TRIM(sales_channel)) AS sales_channel,
    LOWER(TRIM(car_dealer_name)) AS dealer_name,

    CURRENT_DATE AS ta_insert_dt,
    CURRENT_DATE AS ta_update_dt

FROM sa_sales.src_car_sales_offline

UNION ALL

SELECT
    'car_sales' AS source_system,
    'src_car_sales_online' AS source_entity,

    TRIM(id) AS sale_src_id,
    TRIM(date_of_transaction) AS date_of_transaction,

    LOWER(TRIM(employee_id)) AS employee_src_id,
    LOWER(TRIM(employee)) AS employee_full_name,

    LOWER(TRIM(customer_name_and_surname)) AS customer_full_name,
    LOWER(TRIM(customer_country)) AS customer_country,
    LOWER(TRIM(customer_state)) AS customer_state,
    LOWER(TRIM(customer_postal_code)) AS customer_postal_code,
    LOWER(TRIM(customer_city)) AS customer_city,
    LOWER(TRIM(customer_street_name)) AS customer_street_name,
    LOWER(TRIM(customer_building_number)) AS customer_building_number,
    REPLACE(TRIM(customer_telephone_number), ' ', '') AS customer_telephone_number,
    LOWER(TRIM(customer_email)) AS customer_email,

    LOWER(TRIM(brand)) AS brand,
    LOWER(TRIM(car_model)) AS car_model,
    TRIM(car_year) AS car_year,
    TRIM(car_price) AS car_price,

    TRIM(reduction_percent) AS reduction_percent,
    TRIM(income) AS income,

    NULL::text AS commission_rate,
    NULL::text AS commission_earned,

    LOWER(TRIM(payment_method)) AS payment_method,
    LOWER(TRIM(sales_channel)) AS sales_channel,
    LOWER(TRIM(car_dealer_name)) AS dealer_name,

    CURRENT_DATE AS ta_insert_dt,
    CURRENT_DATE AS ta_update_dt

FROM sa_sales.src_car_sales_online;

CREATE TABLE IF NOT EXISTS cl_sales.cl_sales_base_dedup AS
SELECT DISTINCT ON (source_entity, sale_src_id)
    *
FROM cl_sales.cl_sales_base_norm
ORDER BY
    source_entity,
    sale_src_id;


COMMIT;
