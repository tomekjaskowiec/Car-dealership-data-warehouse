-- TD1: business key validation

BEGIN;


DO
$$
    DECLARE
        v_business_key_count integer := 0;


    BEGIN
    SELECT
    COUNT(*) AS duplicate_count
    INTO v_business_key_count
    FROM bl_3nf.ce_sales
    GROUP BY
        source_system,
        source_entity,
        sale_src_id
    HAVING COUNT(*) > 1;

    IF v_business_key_count <> 0 THEN
        RAISE EXCEPTION 'TD1: FAIL : Business key validation failed - duplicated keys';
    ELSE
        RAISE NOTICE 'TD1: SUCCESS : Business key uniqueness validated';

    END IF;

END;
$$;


ROLLBACK;


BEGIN;

DO
$$
DECLARE
    v_invalid_car_prices INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_invalid_car_prices
    FROM bl_3nf.ce_cars
    WHERE price <= 0 AND price <> -1;

    IF v_invalid_car_prices <> 0 THEN
        RAISE EXCEPTION
            'TD2: FAIL : DQ test failed: invalid car prices: %',
            v_invalid_car_prices;
    END IF;

    RAISE NOTICE
        'TD2: SUCCESS : DQ test passed: car prices are valid';
END;
$$;


ROLLBACK;
