-- TI1: referential integrity validation
BEGIN;


DO
$$
DECLARE
    v_invalid_references INTEGER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_invalid_references
    FROM bl_3nf.ce_sales s
    LEFT JOIN bl_3nf.ce_customers_scd c
        ON c.customer_id = s.customer_id
    LEFT JOIN bl_3nf.ce_employees_scd e
        ON e.employee_id = s.employee_id
    LEFT JOIN bl_3nf.ce_payment_methods pm
        ON pm.payment_method_id = s.payment_method_id
    LEFT JOIN bl_3nf.ce_sales_channels sc
        ON sc.sales_channel_id = s.sales_channel_id
    LEFT JOIN bl_3nf.ce_dealers_scd d
        ON d.dealer_id = s.dealer_id
    LEFT JOIN bl_3nf.ce_cars car
        ON car.car_id = s.car_id
    WHERE
           (s.customer_id <> -1 AND c.customer_id IS NULL)
        OR (s.employee_id <> -1 AND e.employee_id IS NULL)
        OR (s.payment_method_id <> -1 AND pm.payment_method_id IS NULL)
        OR (s.sales_channel_id <> -1 AND sc.sales_channel_id IS NULL)
        OR (s.dealer_id <> -1 AND d.dealer_id IS NULL)
        OR (s.car_id <> -1 AND car.car_id IS NULL);

    IF v_invalid_references <> 0 THEN
        RAISE EXCEPTION
            'TI1: FAIL : referential integrity validation failed, invalid sales references found: %',
            v_invalid_references;
        ELSE
            RAISE NOTICE 'TI1: SUCCESS : Sales referential integrity validated';

    END IF;

END;
$$;


ROLLBACK;


BEGIN;

DO
$$
DECLARE
    v_invalid_customer_references INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_invalid_customer_references
    FROM bl_3nf.ce_sales s
    LEFT JOIN bl_3nf.ce_customers_scd c
        ON c.customer_id = s.customer_id
    WHERE s.customer_id <> -1
      AND c.customer_id IS NULL;

    IF v_invalid_customer_references <> 0 THEN
        RAISE EXCEPTION
            'TI2: FAIL : Integration test failed: invalid sales-to-customer references: %',
            v_invalid_customer_references;
    END IF;

    RAISE NOTICE
        'TI2: SUCCESS : Integration test passed: sales-to-customer references are valid';
END;
$$;

ROLLBACK;


BEGIN;

DO
$$
DECLARE
    v_invalid_car_references INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_invalid_car_references
    FROM bl_3nf.ce_sales s
    LEFT JOIN bl_3nf.ce_cars c
        ON c.car_id = s.car_id
    WHERE s.car_id <> -1
      AND c.car_id IS NULL;

    IF v_invalid_car_references <> 0 THEN
        RAISE EXCEPTION
            'TI3: FAIL : Integration test failed: invalid sales-to-car references: %',
            v_invalid_car_references;
    END IF;

    RAISE NOTICE
        'TI3: SUCCESS : Integration test passed: sales-to-car references are valid';
END;
$$;

ROLLBACK;
