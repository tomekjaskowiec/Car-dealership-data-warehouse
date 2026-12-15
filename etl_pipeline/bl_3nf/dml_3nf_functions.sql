-- Layer: cl_sales -> bl_3nf
-- Normalization and deduplication functions (deduplication via DISTINCT).

BEGIN;


--normalization and deduplication functions (deduplication on distinct clause)

CREATE OR REPLACE FUNCTION cl_sales.cl_payment_methods_norm()
RETURNS TABLE (payment_method_src_id TEXT, payment_method_name TEXT, source_system TEXT , source_entity TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.payment_method), ''), 'n.a.')::TEXT AS payment_method_src_id,
        COALESCE(NULLIF(TRIM(src.payment_method), ''), 'n.a.')::TEXT AS payment_method_name,
        COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,
        'cl_sales_base_dedup'::TEXT AS source_entity
    FROM cl_sales.cl_sales_base_dedup src;

END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_sales_channels_norm()
RETURNS TABLE ( sales_channel_src_id TEXT,sales_channel_name TEXT, source_system TEXT , source_entity TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.sales_channel), ''), 'n.a.')::TEXT AS sales_channel_src_id,
        COALESCE(NULLIF(TRIM(src.sales_channel), ''), 'n.a.')::TEXT AS sales_channel_name,
        COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,
        'cl_sales_base_dedup'::TEXT AS source_entity
    FROM cl_sales.cl_sales_base_dedup src;

END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_countries_norm()
RETURNS TABLE (country_name TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')::TEXT AS country_name
    FROM cl_sales.cl_sales_base_dedup src;

END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_states_norm()
RETURNS TABLE (state_name TEXT, country_name TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')::TEXT AS state_name,
        COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')::TEXT AS country_name
    FROM cl_sales.cl_sales_base_dedup src;

END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_cities_norm()
RETURNS TABLE (city_name TEXT, state_name TEXT, country_name TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.')::TEXT AS city_name,
        COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')::TEXT AS state_name,
        COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')::TEXT AS country_name
    FROM cl_sales.cl_sales_base_dedup src;

END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_postal_codes_norm()
RETURNS TABLE
(
    postal_code TEXT,
    city_name TEXT,
    state_name TEXT,
    country_name TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.customer_postal_code), ''), 'n.a.')::TEXT AS postal_code,
        COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.')::TEXT AS city_name,
        COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')::TEXT AS state_name,
        COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')::TEXT AS country_name
    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_address_norm()
RETURNS TABLE
(
    street_name TEXT,
    building_number TEXT,
    postal_code TEXT,
    city_name TEXT,
    state_name TEXT,
    country_name TEXT,
    source_system TEXT,
    source_entity TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.customer_street_name), ''), 'n.a.')::TEXT AS street_name,
        COALESCE(NULLIF(TRIM(src.customer_building_number), ''), 'n.a.')::TEXT AS building_number,
        COALESCE(NULLIF(TRIM(src.customer_postal_code), ''), 'n.a.')::TEXT AS postal_code,
        COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.')::TEXT AS city_name,
        COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')::TEXT AS state_name,
        COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')::TEXT AS country_name,
        COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,
        'cl_sales_base_dedup'::TEXT AS source_entity
    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_cars_norm()
RETURNS TABLE
(
    car_src_id TEXT,
    car_year INT,
    price NUMERIC,
    model_name TEXT,
    brand_name TEXT,
    source_system TEXT,
    source_entity TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        (
            COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')
            || '_' ||
            COALESCE(NULLIF(TRIM(src.car_model), ''), 'n.a.')
            || '_' ||
            COALESCE(NULLIF(TRIM(src.car_year), ''), 'n.a.')
            || '_' ||
            COALESCE(NULLIF(TRIM(src.car_price), ''), 'n.a.')
        )::TEXT AS car_src_id,

        COALESCE(NULLIF(TRIM(src.car_year), ''), '-1')::INT AS car_year,

        COALESCE(NULLIF(TRIM(src.car_price), ''), '-1')::NUMERIC AS price,

        COALESCE(NULLIF(TRIM(src.car_model), ''), 'n.a.')::TEXT AS model_name,

        COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')::TEXT AS brand_name,

        COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,

        'cl_sales_base_dedup'::TEXT AS source_entity

    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_dealers_norm()
RETURNS TABLE
(
    dealer_src_id TEXT,
    dealer_name TEXT,
    source_system TEXT,
    source_entity TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.dealer_name), ''), 'n.a.')::TEXT AS dealer_src_id,
        COALESCE(NULLIF(TRIM(src.dealer_name), ''), 'n.a.')::TEXT AS dealer_name,
        COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,
        'cl_sales_base_dedup'::TEXT AS source_entity
    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_employees_norm()
RETURNS TABLE
(
    employee_src_id TEXT,
    employee_name_surname TEXT,
    source_system TEXT,
    source_entity TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.employee_src_id), ''), 'n.a.')::TEXT AS employee_src_id,
        COALESCE(NULLIF(TRIM(src.employee_full_name), ''), 'n.a.')::TEXT AS employee_name_surname,
        COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,
        'cl_sales_base_dedup'::TEXT AS source_entity
    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_sales_norm()
RETURNS TABLE
(
    sale_src_id TEXT,
    reduction_percent NUMERIC,
    commission_rate NUMERIC,
    commission_earned NUMERIC,
    income NUMERIC,
    transaction_dt DATE,

    customer_src_id TEXT,
    employee_src_id TEXT,
    payment_method_src_id TEXT,
    sales_channel_src_id TEXT,
    dealer_src_id TEXT,
    car_src_id TEXT,

    source_system TEXT,
    source_entity TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.sale_src_id), ''), 'n.a.')::TEXT AS sale_src_id,

        COALESCE(NULLIF(TRIM(src.reduction_percent), ''), '-1')::NUMERIC AS reduction_percent,
        COALESCE(NULLIF(TRIM(src.commission_rate), ''), '-1')::NUMERIC AS commission_rate,
        COALESCE(NULLIF(TRIM(src.commission_earned), ''), '-1')::NUMERIC AS commission_earned,
        COALESCE(NULLIF(TRIM(src.income), ''), '-1')::NUMERIC AS income,

        COALESCE(NULLIF(TRIM(src.date_of_transaction), ''), '1900-01-01')::DATE AS transaction_dt,

        COALESCE(NULLIF(LOWER(TRIM(src.customer_email)), ''), 'n.a.')::TEXT AS customer_src_id,

        COALESCE(NULLIF(TRIM(src.employee_src_id), ''), 'n.a.')::TEXT AS employee_src_id,


        COALESCE(NULLIF(TRIM(src.payment_method), ''), 'n.a.')::TEXT AS payment_method_src_id,
        COALESCE(NULLIF(TRIM(src.sales_channel), ''), 'n.a.')::TEXT AS sales_channel_src_id,

        COALESCE(NULLIF(TRIM(src.dealer_name), ''), 'n.a.')::TEXT AS dealer_src_id,

        (
            COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')
            || '_' ||
            COALESCE(NULLIF(TRIM(src.car_model), ''), 'n.a.')
            || '_' ||
            COALESCE(NULLIF(TRIM(src.car_year), ''), 'n.a.')
            || '_' ||
            COALESCE(NULLIF(TRIM(src.car_price), ''), 'n.a.')
        )::TEXT AS car_src_id,

        COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,
        'cl_sales_base_dedup'::TEXT AS source_entity

    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_brands_norm()
RETURNS TABLE (brand_name TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')::TEXT AS brand_name
    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_models_norm()
RETURNS TABLE (model_name TEXT, brand_name TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        COALESCE(NULLIF(TRIM(src.car_model), ''), 'n.a.')::TEXT AS model_name,
        COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')::TEXT AS brand_name
    FROM cl_sales.cl_sales_base_dedup src;
END;
$$;


CREATE OR REPLACE FUNCTION cl_sales.cl_customer_scd_norm()
RETURNS TABLE
(
    customer_src_id TEXT,
    customer_name_surname TEXT,
    customer_telephone TEXT,
    customer_email TEXT,
    source_system TEXT,
    source_entity TEXT,

    street_name TEXT,
    building_number TEXT,
    postal_code TEXT,
    city_name TEXT,
    state_name TEXT,
    country_name TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
        RETURN QUERY
        WITH src_norm AS (
        SELECT
            COALESCE(NULLIF(TRIM(src.customer_email), ''), 'n.a.')::TEXT AS customer_src_id,

            COALESCE(NULLIF(TRIM(src.customer_full_name), ''), 'n.a.')::TEXT AS customer_name_surname,
            COALESCE(NULLIF(TRIM(src.customer_telephone_number), ''), 'n.a.')::TEXT AS customer_telephone,
            COALESCE(NULLIF(TRIM(src.customer_email), ''), 'n.a.')::TEXT AS customer_email,
            COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')::TEXT AS source_system,
            'cl_sales_base_dedup'::TEXT AS source_entity,

            COALESCE(NULLIF(TRIM(src.customer_street_name), ''), 'n.a.')::TEXT AS street_name,
            COALESCE(NULLIF(TRIM(src.customer_building_number), ''), 'n.a.')::TEXT AS building_number,
            COALESCE(NULLIF(TRIM(src.customer_postal_code), ''), 'n.a.')::TEXT AS postal_code,
            COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.')::TEXT AS city_name,
            COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')::TEXT AS state_name,
            COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')::TEXT AS country_name,
            COALESCE(NULLIF(TRIM(src.sale_src_id), ''), 'n.a.')::TEXT AS sale_src_id_sort,


            src.date_of_transaction AS sale_dt_sort
        FROM cl_sales.cl_sales_base_dedup src
    )
    SELECT DISTINCT ON (
        sn.customer_src_id,
        sn.source_system,
        sn.source_entity
    )
        sn.customer_src_id,
        sn.customer_name_surname,
        sn.customer_telephone,
        sn.customer_email,
        sn.source_system,
        sn.source_entity,
        sn.street_name,
        sn.building_number,
        sn.postal_code,
        sn.city_name,
        sn.state_name,
        sn.country_name
    FROM src_norm sn
    ORDER BY
        sn.customer_src_id,
        sn.source_system,
        sn.source_entity,
        sn.sale_dt_sort DESC NULLS LAST,
        sn.sale_src_id_sort DESC;
END;
$$;

COMMIT;
