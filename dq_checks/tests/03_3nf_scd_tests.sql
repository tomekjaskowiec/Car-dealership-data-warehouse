BEGIN;

DO
$$
DECLARE
    v_overlapping_periods_count INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_overlapping_periods_count
    FROM bl_3nf.ce_customers_scd a
    JOIN bl_3nf.ce_customers_scd b
        ON a.customer_src_id = b.customer_src_id
       AND a.source_system = b.source_system
       AND a.source_entity = b.source_entity
       AND a.customer_id < b.customer_id
       AND a.start_dt <= b.end_dt
       AND b.start_dt <= a.end_dt;

    IF v_overlapping_periods_count <> 0 THEN
        RAISE EXCEPTION
            'TSCD1: FAIL : DQ test failed: overlapping customer SCD periods found: %',
            v_overlapping_periods_count;
    END IF;

    RAISE NOTICE
        'TSCD1: SUCCESS : DQ test passed: customer SCD periods do not overlap';
END;
$$;


ROLLBACK;


BEGIN;

DO
$$
    DECLARE

        v_duplicate_active_customers integer :=0;
    BEGIN
    SELECT COUNT(*)
        INTO v_duplicate_active_customers
        FROM
        (
            SELECT
                customer_src_id,
                source_system,
                source_entity
            FROM bl_3nf.ce_customers_scd
            WHERE is_active = TRUE
            GROUP BY
                customer_src_id,
                source_system,
                source_entity
            HAVING COUNT(*) > 1
        ) duplicate_active_customers;

        IF v_duplicate_active_customers <> 0 THEN
            RAISE EXCEPTION
                'TSCD2: FAIL : SCD validation failed there are customers with more than one active record';
            ELSE
                RAISE NOTICE 'TSCD2: SUCCESS : SCD one active customer SCD record validated';

        END IF;


END
$$;

ROLLBACK;


BEGIN;

DO
$$
DECLARE
    v_invalid_scd_records INTEGER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_invalid_scd_records
    FROM bl_3nf.ce_customers_scd
    WHERE
           start_dt > end_dt
        OR (is_active = TRUE AND end_dt <> DATE '9999-12-31')
        OR (is_active = FALSE AND end_dt = DATE '9999-12-31');

    IF v_invalid_scd_records <> 0 THEN
        RAISE EXCEPTION
            'TSCD3: FAIL : SCD date validation failed';
        ELSE
            RAISE NOTICE 'TSCD3: SUCCESS : Customer SCD dates and statuses validated';


    END IF;

END;
$$;

ROLLBACK;
