-- N1: deduplication in normalisation functions

BEGIN;


INSERT INTO cl_sales.cl_sales_base_dedup
(
    payment_method,
    source_system
)
VALUES
    ('  UT_CASH_PAYMENT  ', '  UT_PM_SYSTEM  '),
    ('UT_CASH_PAYMENT', 'UT_PM_SYSTEM');

DO
$$
DECLARE
    v_result_count INTEGER;
    v_invalid_count INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_result_count
    FROM cl_sales.cl_payment_methods_norm()
    WHERE payment_method_src_id = 'UT_CASH_PAYMENT'
      AND source_system = 'UT_PM_SYSTEM';

    SELECT COUNT(*)
    INTO v_invalid_count
    FROM cl_sales.cl_payment_methods_norm()
    WHERE payment_method_src_id LIKE '% UT_CASH_PAYMENT%'
       OR payment_method_src_id LIKE 'UT_CASH_PAYMENT %'
       OR source_system LIKE '% UT_PM_SYSTEM%'
       OR source_system LIKE 'UT_PM_SYSTEM %';

    IF v_result_count <> 1 THEN
        RAISE EXCEPTION
            'N1: FAIL : expected 1 payment method got %',
            v_result_count;
    END IF;

    IF v_invalid_count <> 0 THEN
        RAISE EXCEPTION
            'N1: FAIL : normalisation error, untrimmed values found';
    ELSE
        RAISE NOTICE 'N1: SUCCESS : payment method and deduplication validated';
    END IF;


END;
$$;


ROLLBACK;


-- N2: normalisation and construction of car_src_id
BEGIN;

INSERT INTO cl_sales.cl_sales_base_dedup
(
    brand,
    car_model,
    car_year,
    car_price,
    source_system
)
VALUES
    (
        '  UT_TestBrand  ',
        '  UT_TestModel  ',
        '2024',
        '35000.50',
        '  UT_CAR_SYSTEM  '
    );

DO
$$
DECLARE
    v_result_count INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_result_count
    FROM cl_sales.cl_cars_norm()
    WHERE car_src_id = 'UT_TestBrand_UT_TestModel_2024_35000.50'
      AND brand_name = 'UT_TestBrand'
      AND model_name = 'UT_TestModel'
      AND car_year = 2024
      AND price = 35000.50
      AND source_system = 'UT_CAR_SYSTEM'
      AND source_entity = 'cl_sales_base_dedup';

    IF v_result_count <> 1 THEN
        RAISE EXCEPTION
            'N2: FAIL : car attributes or car src id count not like expected';
        ELSE
    RAISE NOTICE 'N2: SUCCESS : car normalisation and car src id creation validated';

    END IF;

END;
$$;

ROLLBACK;


-- N3: handling of missing values


BEGIN;

INSERT INTO cl_sales.cl_sales_base_dedup
(
    brand,
    car_model,
    car_year,
    car_price,
    source_system
)
VALUES
    (
        NULL,
        '',
        '',
        '',
        NULL
    );

DO
$$
DECLARE
    v_result_count INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_result_count
    FROM cl_sales.cl_cars_norm()
    WHERE car_src_id = 'n.a.'
      AND car_year = -1
      AND price = -1
      AND source_system = 'MANUAL';

    IF v_result_count < 1 THEN
        RAISE EXCEPTION
            'N3: FAIL : Missing car attributes were not replaced with expected default values';
    ELSE
            RAISE NOTICE 'N3: SUCCESS : default values for missing car attributes validated';
    END IF;


END;
$$;

ROLLBACK;
