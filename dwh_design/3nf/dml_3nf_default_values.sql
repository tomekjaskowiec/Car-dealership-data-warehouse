BEGIN;

INSERT INTO BL_3NF.CE_COUNTRIES
(
    country_id,
    country_name,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_COUNTRIES
    WHERE country_id = -1
);


INSERT INTO BL_3NF.CE_STATES
(
    state_id,
    state_name,
    country_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    -1,
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_STATES
    WHERE state_id = -1
);


INSERT INTO BL_3NF.CE_CITIES
(
    city_id,
    city_name,
    state_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    -1,
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_CITIES
    WHERE city_id = -1
);


INSERT INTO BL_3NF.CE_POSTAL_CODES
(
    postal_code_id,
    postal_code,
    city_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    -1,
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_POSTAL_CODES
    WHERE postal_code_id = -1
);


INSERT INTO BL_3NF.CE_ADDRESS
(
    address_id,
    street_name,
    building_number,
    postal_code_id,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    -1,
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_ADDRESS
    WHERE address_id = -1
);


INSERT INTO BL_3NF.CE_BRANDS
(
    brand_id,
    brand_name,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_BRANDS
    WHERE brand_id = -1
);


INSERT INTO BL_3NF.CE_MODELS
(
    model_id,
    model_name,
    brand_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    -1,
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_MODELS
    WHERE model_id = -1
);


INSERT INTO BL_3NF.CE_CARS
(
    car_id,
    car_src_id,
    model_id,
    car_year,
    price,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    -1,
    -1,
    -1,
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_CARS
    WHERE car_id = -1
);


INSERT INTO BL_3NF.CE_PAYMENT_METHODS
(
    payment_method_id,
    payment_method_src_id,
    payment_method_name,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_PAYMENT_METHODS
    WHERE payment_method_id = -1
);


INSERT INTO BL_3NF.CE_SALES_CHANNELS
(
    sales_channel_id,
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
    'MANUAL',
    'MANUAL',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_SALES_CHANNELS
    WHERE sales_channel_id = -1
);


INSERT INTO BL_3NF.CE_EMPLOYEES_SCD
(
    employee_id,
    employee_src_id,
    employee_name_surname,
    source_system,
    source_entity,
    is_active,
    start_dt,
    end_dt,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    'MANUAL',
    'MANUAL',
    true,
    DATE '1900-01-01',
    DATE '9999-12-31',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_EMPLOYEES_SCD
    WHERE employee_id = -1
);


INSERT INTO BL_3NF.CE_CUSTOMERS_SCD
(
    customer_id,
    customer_src_id,
    customer_name_surname,
    address_id,
    customer_telephone,
    customer_email,
    source_system,
    source_entity,
    is_active,
    start_dt,
    end_dt,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    -1,
    'n.a.',
    'n.a.',
    'MANUAL',
    'MANUAL',
    true,
    DATE '1900-01-01',
    DATE '9999-12-31',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_CUSTOMERS_SCD
    WHERE customer_id = -1
);


INSERT INTO BL_3NF.CE_DEALERS_SCD
(
    dealer_id,
    dealer_src_id,
    dealer_name,
    source_system,
    source_entity,
    is_active,
    start_dt,
    end_dt,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    -1,
    'n.a.',
    'n.a.',
    'MANUAL',
    'MANUAL',
    true,
    DATE '1900-01-01',
    DATE '9999-12-31',
    DATE '1900-01-01',
    DATE '1900-01-01'
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_DEALERS_SCD
    WHERE dealer_id = -1
);


COMMIT;
