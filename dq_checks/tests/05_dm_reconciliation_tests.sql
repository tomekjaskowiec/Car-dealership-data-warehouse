BEGIN;


DO
$$
DECLARE
    v_missing_cars INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_missing_cars
    FROM bl_3nf.ce_cars src
    LEFT JOIN bl_dm.dim_cars trg
        ON trg.car_src_id = src.car_src_id
       AND trg.source_system = 'bl_3nf'
       AND trg.source_entity = 'ce_cars'
    WHERE trg.car_surr_id IS NULL;

    IF v_missing_cars <> 0 THEN
        RAISE EXCEPTION
            'RD1: FAIL: 3NF-to-DM reconciliation failed: car dimension records missing: %',
            v_missing_cars;
    END IF;

    RAISE NOTICE
        'RD1: SUCCESS: 3NF-to-DM reconciliation passed: car dimension';
END;
$$;


ROLLBACK;
