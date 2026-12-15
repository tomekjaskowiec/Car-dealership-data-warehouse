BEGIN;


INSERT INTO BL_DM.DIM_PAYMENTS
(
    payment_surr_id,

    payment_src_id,
    payment_method_name,

    sales_channel_src_id,
    sales_channel_name,

    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,

    'n.a.',
    'n.a.',

    'n.a.',
    'n.a.',

    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_DM.DIM_PAYMENTS
    WHERE payment_surr_id = -1
);


INSERT INTO BL_DM.DIM_DEALERS_SCD
(
    dealer_surr_id,
    dealer_src_id,
    dealer_name,
    is_active,
    start_dt,
    end_dt,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    true,
    DATE '1900-01-01',
    DATE '9999-12-31',
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_DM.DIM_DEALERS_SCD
    WHERE dealer_surr_id = -1
);


INSERT INTO BL_DM.DIM_CARS
(
    car_surr_id,
    car_src_id,
    car_brand,
    car_model,
    price,
    car_year,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    'n.a.',
    -1,
    -1,
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_DM.DIM_CARS
    WHERE car_surr_id = -1
);


INSERT INTO BL_DM.DIM_EMPLOYEES_SCD
(
    employee_surr_id,
    employee_src_id,
    employee_name_surname,
    is_active,
    start_dt,
    end_dt,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    true,
    DATE '1900-01-01',
    DATE '9999-12-31',
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_DM.DIM_EMPLOYEES_SCD
    WHERE employee_surr_id = -1
);


INSERT INTO BL_DM.DIM_CUSTOMERS_SCD
(
    customer_surr_id,
    customer_src_id,
    customer_name_surname,
    customer_country,
    customer_state,
    customer_city,
    customer_postal_code,
    customer_street_name,
    customer_building_number,
    customer_telephone,
    customer_email,
    is_active,
    start_dt,
    end_dt,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    'n.a.',
    'n.a.',
    'n.a.',
    'n.a.',
    'n.a.',
    'n.a.',
    'n.a.',
    'n.a.',
    true,
    DATE '1900-01-01',
    DATE '9999-12-31',
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_DM.DIM_CUSTOMERS_SCD
    WHERE customer_surr_id = -1
);


INSERT INTO BL_DM.DIM_TIME_DAY
(
    transaction_dt, day_of_week_number, day_of_week_desc, weekend_flag, week_number, day_of_month_number, month_value, month_desc, quarter_value, quarter_desc, year_value
)
SELECT
    DATE '1900-01-01',
    -1,
    'n.a.',
    false,
    -1,
    -1,
    -1,
    'n.a.',
    -1,
    'n.a.',
    -1
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_DM.DIM_TIME_DAY
    WHERE transaction_dt = DATE '1900-01-01'
);


COMMIT;
