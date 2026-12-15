BEGIN;

DO
$$
DECLARE
    v_duplicate_fact_keys INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_duplicate_fact_keys
    FROM
    (
        SELECT
            transaction_src_id,
            source_system,
            source_entity
        FROM bl_dm.fct_sales_dd
        GROUP BY
            transaction_src_id,
            source_system,
            source_entity
        HAVING COUNT(*) > 1
    ) duplicate_keys;

    IF v_duplicate_fact_keys <> 0 THEN
        RAISE EXCEPTION
            'DD1: FAIL: DM DQ test failed: duplicate fact business-key groups found: %',
            v_duplicate_fact_keys;
    END IF;

    RAISE NOTICE
        'DD1: SUCCESS: DM DQ test passed: fct_sales_dd business key is unique';
END;
$$;


ROLLBACK;
