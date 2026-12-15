-- TRUNCATE TABLE
--     bl_3nf.ce_cars,
--     bl_3nf.ce_cities,
--     bl_3nf.ce_payment_methods,
--     bl_3nf.ce_countries,
--     bl_3nf.ce_states,
--     bl_3nf.ce_address,
--     bl_3nf.ce_postal_codes,
--     bl_3nf.ce_sales_channels,
--     bl_3nf.ce_sales
-- RESTART IDENTITY CASCADE;
--


BEGIN;

INSERT INTO BL_3NF.CE_PAYMENT_METHODS
(
    payment_method_src_id,
    payment_method_name,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(payment_method), ''), 'n.a.') AS payment_method_src_id,
    COALESCE(NULLIF(TRIM(payment_method), ''), 'n.a.') AS payment_method_name,
    COALESCE(NULLIF(TRIM(source_system), ''), 'MANUAL') AS source_system,
    'cl_sales_base_dedup' AS source_entity,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_PAYMENT_METHODS trg
    WHERE trg.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
      AND trg.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')
      AND trg.payment_method_src_id = COALESCE(NULLIF(TRIM(src.payment_method), ''), 'n.a.')
);

COMMIT;

BEGIN;

INSERT INTO BL_3NF.CE_SALES_CHANNELS
(
    sales_channel_src_id,
    sales_channel_name,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(sales_channel), ''), 'n.a.') AS sales_channel_src_id,
    COALESCE(NULLIF(TRIM(sales_channel), ''), 'n.a.') AS sales_channel_name,
    COALESCE(NULLIF(TRIM(source_system), ''), 'MANUAL') AS source_system,
    'cl_sales_base_dedup' AS source_entity,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_SALES_CHANNELS trg
    WHERE trg.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
      AND trg.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')
      AND trg.sales_channel_src_id = COALESCE(NULLIF(TRIM(src.sales_channel), ''), 'n.a.')
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_COUNTRIES
(
    country_name,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(customer_country), ''), 'n.a.') AS country_name,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_COUNTRIES trg
    WHERE trg.country_name = COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_STATES
(
    state_name,
    country_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.') AS state_name,
    COALESCE(c.country_id, -1) AS country_id,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
LEFT JOIN BL_3NF.CE_COUNTRIES c
    ON c.country_name = COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_STATES trg
    WHERE trg.state_name = COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')
      AND trg.country_id = COALESCE(c.country_id, -1)
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_CITIES
(
    city_name,
    state_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.') AS city_name,
    COALESCE(st.state_id, -1) AS state_id,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
LEFT JOIN BL_3NF.CE_COUNTRIES c
    ON c.country_name = COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')
LEFT JOIN BL_3NF.CE_STATES st
    ON st.state_name = COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')
   AND st.country_id = COALESCE(c.country_id, -1)
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_CITIES trg
    WHERE trg.city_name = COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.')
      AND trg.state_id = COALESCE(st.state_id, -1)
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_POSTAL_CODES
(
    postal_code,
    city_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(src.customer_postal_code), ''), 'n.a.') AS postal_code,
    COALESCE(ct.city_id, -1) AS city_id,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
LEFT JOIN BL_3NF.CE_COUNTRIES c
    ON c.country_name = COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')
LEFT JOIN BL_3NF.CE_STATES st
    ON st.state_name = COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')
   AND st.country_id = COALESCE(c.country_id, -1)
LEFT JOIN BL_3NF.CE_CITIES ct
    ON ct.city_name = COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.')
   AND ct.state_id = COALESCE(st.state_id, -1)
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_POSTAL_CODES trg
    WHERE trg.postal_code = COALESCE(NULLIF(TRIM(src.customer_postal_code), ''), 'n.a.')
      AND trg.city_id = COALESCE(ct.city_id, -1)
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_ADDRESS
(
    street_name,
    building_number,
    postal_code_id,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    COALESCE(NULLIF(TRIM(src.street_name), ''), 'n.a.') AS street_name,
    COALESCE(NULLIF(TRIM(src.building_number), ''), 'n.a.') AS building_number,
    COALESCE(pc.postal_code_id, -1) AS postal_code_id,
    COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL') AS source_system,
    'cl_adresses_dedup' AS source_entity,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_addresses_dedup src
LEFT JOIN BL_3NF.CE_COUNTRIES c
    ON c.country_name = COALESCE(NULLIF(TRIM(src.country_name), ''), 'n.a.')
LEFT JOIN BL_3NF.CE_STATES st
    ON st.state_name = COALESCE(NULLIF(TRIM(src.state_name), ''), 'n.a.')
   AND st.country_id = COALESCE(c.country_id, -1)
LEFT JOIN BL_3NF.CE_CITIES ct
    ON ct.city_name = COALESCE(NULLIF(TRIM(src.city_name), ''), 'n.a.')
   AND ct.state_id = COALESCE(st.state_id, -1)
LEFT JOIN BL_3NF.CE_POSTAL_CODES pc
    ON pc.postal_code = COALESCE(NULLIF(TRIM(src.postal_code), ''), 'n.a.')
   AND pc.city_id = COALESCE(ct.city_id, -1)
ON CONFLICT ON CONSTRAINT uq_ce_address_natural DO NOTHING;

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_BRANDS
(
    brand_name,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(brand), ''), 'n.a.') AS brand_name,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_BRANDS trg
    WHERE trg.brand_name = COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_MODELS
(
    model_name,
    brand_id,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(src.car_model), ''), 'n.a.') AS model_name,
    COALESCE(b.brand_id, -1) AS brand_id,
    CURRENT_DATE,
    CURRENT_DATE
FROM cl_sales.cl_sales_base_dedup src
LEFT JOIN BL_3NF.CE_BRANDS b
    ON b.brand_name = COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_MODELS trg
    WHERE trg.model_name = COALESCE(NULLIF(TRIM(src.car_model), ''), 'n.a.')
      AND trg.brand_id = COALESCE(b.brand_id, -1)
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_EMPLOYEES_SCD
(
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
SELECT DISTINCT ON (COALESCE(NULLIF(TRIM(src.employee_src_id), ''), 'n.a.'))
    COALESCE(NULLIF(TRIM(src.employee_src_id), ''), 'n.a.') AS employee_src_id,

    COALESCE(
        NULLIF(TRIM(src.employee_full_name), ''),
        'n.a.'
    ) AS employee_name_surname,


    COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL') AS source_system,
    'cl_employees_map' AS source_entity,

    true AS is_active,
    CURRENT_DATE AS start_dt,
    DATE '9999-12-31' AS end_dt,

    CURRENT_DATE AS ta_insert_dt,
    CURRENT_DATE AS ta_update_dt
FROM cl_sales.cl_sales_base_dedup src
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_EMPLOYEES_SCD trg
    WHERE trg.employee_src_id = COALESCE(NULLIF(TRIM(src.employee_src_id), ''), 'n.a.')
      AND trg.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
      AND trg.source_entity = 'cl_employees_map'
      AND trg.is_active = true
)
ORDER BY
    COALESCE(NULLIF(TRIM(src.employee_src_id), ''), 'n.a.'),
    src.source_entity;

COMMIT;


---ssajflhads;lfhjsddfdsF sajas;dglkas;gmn
-- tutaj car_Src_id zrobione w staging


BEGIN;

INSERT INTO BL_3NF.CE_CARS
(
    car_src_id,
    model_id,
    car_year,
    price,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(src.car_src_id), ''), 'n.a.') AS car_src_id,

    COALESCE(m.model_id, -1) AS model_id,

    COALESCE(NULLIF(TRIM(src.car_year), ''), '-1')::integer AS car_year,

    COALESCE(NULLIF(TRIM(src.car_price), ''), '-1')::numeric(18, 2) AS price,

    COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL') AS source_system,
    'cl_cars_dedup' AS source_entity,

    CURRENT_DATE AS ta_insert_dt,
    CURRENT_DATE AS ta_update_dt

FROM cl_sales.cl_cars_dedup src

LEFT JOIN BL_3NF.CE_BRANDS b
    ON b.brand_name = COALESCE(NULLIF(TRIM(src.brand_name), ''), 'n.a.')

LEFT JOIN BL_3NF.CE_MODELS m
    ON m.model_name = COALESCE(NULLIF(TRIM(src.model_name), ''), 'n.a.')
   AND m.brand_id = COALESCE(b.brand_id, -1)

WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_CARS trg
    WHERE trg.car_src_id = COALESCE(NULLIF(TRIM(src.car_src_id), ''), 'n.a.')
      AND trg.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
      AND trg.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_DEALERS_SCD
(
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
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(src.dealer_name), ''), 'n.a.') AS dealer_src_id,
    COALESCE(NULLIF(TRIM(src.dealer_name), ''), 'n.a.') AS dealer_name,
    COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL') AS source_system,
    'cl_sales_base_dedup' AS source_entity,
    true AS is_active,
    CURRENT_DATE AS start_dt,
    DATE '9999-12-31' AS end_dt,
    CURRENT_DATE AS ta_insert_dt,
    CURRENT_DATE AS ta_update_dt
FROM cl_sales.cl_sales_base_dedup src
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_DEALERS_SCD trg
    WHERE trg.dealer_src_id = COALESCE(NULLIF(TRIM(src.dealer_name), ''), 'n.a.')
      AND trg.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
      AND trg.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')
      AND trg.is_active = true
);

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_CUSTOMERS_SCD
(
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
SELECT DISTINCT ON (COALESCE(NULLIF(TRIM(src.customer_full_name), ''), 'n.a.'))
    COALESCE(NULLIF(TRIM(src.customer_full_name), ''), 'n.a.') AS customer_src_id,

    COALESCE(
        NULLIF(TRIM(src.customer_full_name), ''),
        'n.a.'
    ) AS customer_name_surname,


    COALESCE(a.address_id, -1) AS address_id,

    COALESCE(NULLIF(TRIM(src.customer_telephone_number), ''), 'n.a.') AS customer_telephone,
    COALESCE(NULLIF(TRIM(src.customer_email), ''), 'n.a.') AS customer_email,

    COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL') AS source_system,
    'cl_customers_map' AS source_entity,

    true AS is_active,
    CURRENT_DATE AS start_dt,
    DATE '9999-12-31' AS end_dt,
    CURRENT_DATE AS ta_insert_dt,
    CURRENT_DATE AS ta_update_dt
FROM cl_sales.cl_sales_base_dedup src
LEFT JOIN BL_3NF.CE_COUNTRIES c
    ON c.country_name = COALESCE(NULLIF(TRIM(src.customer_country), ''), 'n.a.')
LEFT JOIN BL_3NF.CE_STATES st
    ON st.state_name = COALESCE(NULLIF(TRIM(src.customer_state), ''), 'n.a.')
   AND st.country_id = COALESCE(c.country_id, -1)
LEFT JOIN BL_3NF.CE_CITIES ct
    ON ct.city_name = COALESCE(NULLIF(TRIM(src.customer_city), ''), 'n.a.')
   AND ct.state_id = COALESCE(st.state_id, -1)
LEFT JOIN BL_3NF.CE_POSTAL_CODES pc
    ON pc.postal_code = COALESCE(NULLIF(TRIM(src.customer_postal_code), ''), 'n.a.')
   AND pc.city_id = COALESCE(ct.city_id, -1)
LEFT JOIN BL_3NF.CE_ADDRESS a
    ON a.street_name = COALESCE(NULLIF(TRIM(src.customer_street_name), ''), 'n.a.')
   AND a.building_number = COALESCE(NULLIF(TRIM(src.customer_building_number), ''), 'n.a.')
   AND a.postal_code_id = COALESCE(pc.postal_code_id, -1)
WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_CUSTOMERS_SCD trg
    WHERE trg.customer_src_id = COALESCE(NULLIF(TRIM(src.customer_full_name), ''), 'n.a.')
      AND trg.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
      AND trg.source_entity = 'cl_customers_map'
      AND trg.is_active = true
)
ORDER BY
    COALESCE(NULLIF(TRIM(src.customer_full_name), ''), 'n.a.'),
    CASE
        WHEN src.source_entity = 'src_car_sales_offline' THEN 1
        WHEN src.source_entity = 'src_car_sales_online' THEN 2
        ELSE 3
    END;

COMMIT;


BEGIN;

INSERT INTO BL_3NF.CE_SALES
(
    sale_src_id,
    reduction_percent,
    commission_rate,
    commission_earned,
    income,
    transaction_dt,
    customer_id,
    employee_id,
    payment_method_id,
    sales_channel_id,
    dealer_id,
    car_id,
    source_system,
    source_entity,
    ta_insert_dt,
    ta_update_dt
)
SELECT
    COALESCE(NULLIF(TRIM(src.sale_src_id), ''), 'n.a.') AS sale_src_id,

    COALESCE(NULLIF(REPLACE(TRIM(src.reduction_percent), ',', '.'), ''), '-1')::numeric(5, 2) AS reduction_percent,

    COALESCE(NULLIF(REPLACE(TRIM(src.commission_rate), ',', '.'), ''), '-1')::numeric(9, 6) AS commission_rate,

    COALESCE(NULLIF(REPLACE(TRIM(src.commission_earned), ',', '.'), ''), '-1')::numeric(18, 2) AS commission_earned,

    COALESCE(NULLIF(REPLACE(TRIM(src.income), ',', '.'), ''), '-1')::numeric(18, 2) AS income,

    COALESCE(NULLIF(TRIM(src.date_of_transaction), ''), '1900-01-01')::date AS transaction_dt,

    COALESCE(cust.customer_id, -1) AS customer_id,
    COALESCE(emp.employee_id, -1) AS employee_id,
    COALESCE(pm.payment_method_id, -1) AS payment_method_id,
    COALESCE(sc.sales_channel_id, -1) AS sales_channel_id,
    COALESCE(d.dealer_id, -1) AS dealer_id,
    COALESCE(car.car_id, -1) AS car_id,

    COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL') AS source_system,
    'cl_sales_base_dedup' AS source_entity,

    CURRENT_DATE AS ta_insert_dt,
    CURRENT_DATE AS ta_update_dt

FROM cl_sales.cl_sales_base_dedup src

LEFT JOIN BL_3NF.CE_CUSTOMERS_SCD cust
    ON cust.customer_src_id = COALESCE(NULLIF(TRIM(src.customer_full_name), ''), 'n.a.')
   AND cust.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
   AND cust.source_entity = 'cl_customers_map'
   AND cust.is_active = true

LEFT JOIN BL_3NF.CE_EMPLOYEES_SCD emp
    ON emp.employee_src_id = COALESCE(NULLIF(TRIM(src.employee_src_id), ''), 'n.a.')
   AND emp.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
   AND emp.source_entity = 'cl_employees_map'
   AND emp.is_active = true

LEFT JOIN BL_3NF.CE_PAYMENT_METHODS pm
    ON pm.payment_method_src_id = COALESCE(NULLIF(TRIM(src.payment_method), ''), 'n.a.')
   AND pm.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
   AND pm.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')

LEFT JOIN BL_3NF.CE_SALES_CHANNELS sc
    ON sc.sales_channel_src_id = COALESCE(NULLIF(TRIM(src.sales_channel), ''), 'n.a.')
   AND sc.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
   AND sc.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')

LEFT JOIN BL_3NF.CE_DEALERS_SCD d
    ON d.dealer_src_id = COALESCE(NULLIF(TRIM(src.dealer_name), ''), 'n.a.')
   AND d.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
   AND d.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')
   AND d.is_active = true

LEFT JOIN BL_3NF.CE_CARS car
    ON car.car_src_id =
        COALESCE(NULLIF(TRIM(src.brand), ''), 'n.a.')|| '_' ||COALESCE(NULLIF(TRIM(src.car_model), ''), 'n.a.')|| '_' ||COALESCE(NULLIF(TRIM(src.car_year), ''), 'n.a.')|| '_' ||COALESCE(NULLIF(TRIM(src.car_price), ''), 'n.a.')
   AND car.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
   AND car.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')

WHERE NOT EXISTS (
    SELECT 1
    FROM BL_3NF.CE_SALES trg
    WHERE trg.source_system = COALESCE(NULLIF(TRIM(src.source_system), ''), 'MANUAL')
      AND trg.source_entity = COALESCE(NULLIF(TRIM(src.source_entity), ''), 'MANUAL')
      AND trg.sale_src_id = COALESCE(NULLIF(TRIM(src.sale_src_id), ''), 'n.a.')
);

COMMIT;
