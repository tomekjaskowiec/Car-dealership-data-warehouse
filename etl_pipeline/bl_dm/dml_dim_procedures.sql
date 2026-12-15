BEGIN;

CREATE OR REPLACE PROCEDURE cl_sales.dim_payments_insert()
LANGUAGE plpgsql
AS
$$
    DECLARE
        procedure_name TEXT :='cl_sales.dim_payments_insert';

        rows_affected INT := 0;
        v_row_count INT := 0;


--         bound_cur cursor for SELECT DISTINCT pm.payment_method_src_id,pm.payment_method_name, salech.sales_channel_src_id, salech.sales_channel_name, pm.source_system, pm.source_entity
--                FROM bl_3nf.ce_payment_methods pm
--         JOIN bl_3nf.ce_sales cs on pm.payment_method_id = cs.payment_method_id
--         JOIN bl_3nf.ce_sales_channels salech ON cs.sales_channel_id = salech.sales_channel_id;

        rec record;

        ref_cur refcursor;

        exc text;

    BEGIN


        exc := format('SELECT DISTINCT pm.payment_method_src_id,pm.payment_method_name, salech.sales_channel_src_id, salech.sales_channel_name, pm.source_system, pm.source_entity
            FROM bl_3nf.ce_payment_methods pm
            JOIN bl_3nf.ce_sales cs on pm.payment_method_id = cs.payment_method_id
            JOIN bl_3nf.ce_sales_channels salech ON cs.sales_channel_id = salech.sales_channel_id');


        OPEN ref_cur FOR EXECUTE exc;

        LOOP

            FETCH ref_cur INTO rec;

            EXIT WHEN NOT FOUND;


            INSERT INTO bl_dm.dim_payments (payment_src_id, payment_method_name, sales_channel_src_id,  sales_channel_name, source_system, source_entity, ta_insert_dt, ta_update_dt)
            VALUES(
                rec.payment_method_src_id,
                rec.payment_method_name,

                rec.sales_channel_src_id,
                rec.sales_channel_name,
                'bl_3nf',
               'ce_payment_methods,ce_sales_channels',

                current_date,
                current_date
            )ON CONFLICT(payment_src_id,sales_channel_src_id,source_system, source_entity) DO NOTHING;
            GET DIAGNOSTICS v_row_count := ROW_COUNT;

            rows_affected := rows_affected + v_row_count;

        END LOOP;

        close ref_cur;

    RAISE NOTICE 'procedure % finished, rows affected: %', procedure_name, rows_affected;
    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);


    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'procedure % not finished %,%',
                procedure_name,SQLSTATE,SQLERRM;

            CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);


    RAISE;

    END;
$$;


DROP TYPE IF EXISTS cl_sales.dim_cars_rec CASCADE;

CREATE TYPE  cl_sales.dim_cars_rec AS
(
    car_src_id TEXT,
    car_brand TEXT,
    car_model TEXT,
    price NUMERIC,
    car_year INT,
    source_system TEXT,
    source_entity TEXT
);


CREATE OR REPLACE PROCEDURE cl_sales.dim_cars_insert()
LANGUAGE plpgsql
AS
$$
    DECLARE
        procedure_name TEXT :='cl_sales.dim_cars_insert';

        rows_affected INT := 0;
        v_row_count INT := 0;


bound_cur CURSOR FOR
    SELECT DISTINCT
        car.car_src_id,
        brand.brand_name AS car_brand,
        model.model_name AS car_model,car.price,car.car_year,
        'bl_3nf'::TEXT AS source_system, 'ce_cars'::TEXT AS source_entity
    FROM bl_3nf.ce_cars car
    JOIN bl_3nf.ce_models model  ON model.model_id = car.model_id
    JOIN bl_3nf.ce_brands brand  ON brand.brand_id = model.brand_id;


        rec cl_sales.dim_cars_rec;

    BEGIN

        FOR rec IN bound_cur LOOP


            INSERT INTO bl_dm.dim_cars
        (
            car_src_id,
            car_brand,
            car_model,
            price,
            car_year,


            source_system,
            source_entity,

            ta_insert_dt,ta_update_dt
        )
        VALUES
        (
            rec.car_src_id,
            rec.car_brand,
            rec.car_model,
            rec.price,
            rec.car_year,
            rec.source_system,
            rec.source_entity,
            CURRENT_DATE,
            CURRENT_DATE
        )
        ON CONFLICT (car_src_id, source_system, source_entity)
        DO NOTHING;
            GET DIAGNOSTICS v_row_count:=ROW_COUNT ;
            rows_affected:=rows_affected+v_row_count;

        END LOOP;


    RAISE NOTICE 'procedure % finished, rows affected: %', procedure_name, rows_affected;
    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);


    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'procedure % not finished %,%',
                procedure_name,SQLSTATE,SQLERRM;

            CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);


    RAISE;

    END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.dim_dealers_scd_insert()
LANGUAGE plpgsql
AS
$$
    DECLARE
        procedure_name TEXT :='cl_sales.dim_dealers_scd_insert';
        v_rows_affected INT :=0;
        row_active RECORD;
        rows_changed INT :=0;
        changed BOOLEAN:= FALSE;


        bound_cur cursor for
        SELECT DISTINCT  dealer_src_id, dealer_name, is_active, start_dt, end_dt, source_system, source_entity, ta_insert_dt, ta_update_dt
        FROM bl_3nf.ce_dealers_scd
        WHERE is_active=TRUE;


        rec record;


    BEGIN

        FOR rec IN bound_cur LOOP

            SELECT *
            INTO row_active
            FROM bl_dm.dim_dealers_scd c_check
            WHERE c_check.dealer_src_id=rec.dealer_src_id
            AND c_check.is_active=TRUE;


            IF NOT FOUND THEN

                INSERT INTO bl_dm.dim_dealers_scd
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
                    VALUES
                    (
                        rec.dealer_src_id,
                        rec.dealer_name,
                        'bl_3nf',
                        'ce_dealers_scd',
                        TRUE,
                        CURRENT_DATE,
                        DATE '9999-12-31',
                        CURRENT_DATE,
                        CURRENT_DATE
                    )ON CONFLICT(source_system, source_entity, dealer_src_id, start_dt) DO NOTHING;
                v_rows_affected:=v_rows_affected+1;

            ELSIF row_active.dealer_name IS DISTINCT FROM rec.dealer_name THEN

                    IF row_active.start_dt=CURRENT_DATE THEN
                        UPDATE bl_dm.dim_dealers_scd d
                        SET dealer_name = rec.dealer_name,
                            ta_update_dt = CURRENT_DATE
                        WHERE d.dealer_surr_id = row_active.dealer_surr_id;

                        v_rows_affected:=v_rows_affected+1;
                        rows_changed:=rows_changed+1;
                        changed:=TRUE;
                    ELSE
                        UPDATE bl_dm.dim_dealers_scd d
                        SET is_active=FALSE,
                            end_dt=CURRENT_DATE-1,
                            ta_update_dt=CURRENT_DATE
                        WHERE d.dealer_surr_id=row_active.dealer_surr_id;

                        v_rows_affected:=v_rows_affected+1;

                        INSERT INTO bl_dm.dim_dealers_scd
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
                        VALUES
                        (
                            rec.dealer_src_id,
                            rec.dealer_name,

                            'bl_3nf',
                            'ce_dealers_scd',

                            TRUE,
                            CURRENT_DATE,
                            DATE '9999-12-31',
                            CURRENT_DATE,
                            CURRENT_DATE
                        );
                    end if;
            END IF;
        END LOOP;


    RAISE NOTICE 'procedure % finished, rows affected: %', procedure_name, v_rows_affected;
    CALL cl_sales.logger(procedure_name,v_rows_affected, 'SUCCESSFUL INSERT', true);


    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'procedure % not finished %,%',
                procedure_name,SQLSTATE,SQLERRM;

            CALL cl_sales.logger(procedure_name,v_rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
    RAISE;

    END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.dim_customers_scd_insert()
LANGUAGE plpgsql
AS
$$
    DECLARE
        procedure_name TEXT :='cl_sales.dim_customers_scd_insert';

        rows_affected INT := 0;
        rows_changed INT := 0;
        rows_inserted INT := 0;

        v_row_count INT := 0;

        row_active RECORD;
        changed BOOLEAN:= FALSE;


        bound_cur CURSOR FOR
        SELECT DISTINCT
            cust.customer_src_id,
            cust.customer_name_surname,

            COALESCE(c.country_name, 'n.a.') AS customer_country,
            COALESCE(cs.state_name, 'n.a.') AS customer_state,
            COALESCE(cc.city_name, 'n.a.') AS customer_city,
            COALESCE(pc.postal_code, 'n.a.') AS customer_postal_code,
            COALESCE(ca.street_name, 'n.a.') AS customer_street_name,
            COALESCE(ca.building_number, 'n.a.') AS customer_building_number,

            COALESCE(cust.customer_telephone, 'n.a.') AS customer_telephone,
            COALESCE(cust.customer_email, 'n.a.') AS customer_email,

            cust.source_system,
            cust.source_entity,

            cust.is_active,
            cust.start_dt,
            cust.end_dt,
            cust.ta_insert_dt,
            cust.ta_update_dt

        FROM bl_3nf.ce_customers_scd cust
        LEFT JOIN bl_3nf.ce_address ca
            ON cust.address_id = ca.address_id
        LEFT JOIN bl_3nf.ce_postal_codes pc
            ON ca.postal_code_id = pc.postal_code_id
        LEFT JOIN bl_3nf.ce_cities cc
            ON pc.city_id = cc.city_id
        LEFT JOIN bl_3nf.ce_states cs
            ON cc.state_id = cs.state_id
        LEFT JOIN bl_3nf.ce_countries c
            ON cs.country_id = c.country_id
        WHERE cust.is_active=TRUE;


        rec record;


    BEGIN

        FOR rec IN bound_cur LOOP

            SELECT *
            INTO row_active
            FROM bl_dm.dim_customers_scd c_check
            WHERE c_check.customer_src_id=rec.customer_src_id
            AND c_check.is_active=TRUE;


            IF NOT FOUND THEN

                INSERT INTO bl_dm.dim_customers_scd
                    (
                        customer_src_id,
                        customer_name_surname,

                        customer_country,
                        customer_state,
                        customer_city,
                        customer_postal_code,
                        customer_street_name,
                        customer_building_number,
                        customer_email,
                        customer_telephone,


                        source_system,
                        source_entity,
                        is_active,
                        start_dt,
                        end_dt,
                        ta_insert_dt,
                        ta_update_dt
                    )
                    VALUES
                    (
                        rec.customer_src_id,
                        rec.customer_name_surname,

                        rec.customer_country,
                        rec.customer_state,
                        rec.customer_city,
                        rec.customer_postal_code,
                        rec.customer_street_name,
                        rec.customer_building_number,

                        rec.customer_email,
                        rec.customer_telephone,


                        'bl_3nf',
                        'ce_customers_scd',

                        TRUE,
                        CURRENT_DATE,
                        DATE '9999-12-31',

                        CURRENT_DATE,
                        CURRENT_DATE
                    )ON CONFLICT(source_system, source_entity, customer_src_id, start_dt) DO NOTHING;
                    GET DIAGNOSTICS v_row_count = ROW_COUNT;

                    rows_affected := rows_affected + v_row_count;
                    rows_inserted := rows_inserted + v_row_count;

            ELSIF  row_active.customer_name_surname IS DISTINCT FROM rec.customer_name_surname
                   OR row_active.customer_country IS DISTINCT FROM rec.customer_country
                   OR row_active.customer_state IS DISTINCT FROM rec.customer_state
                   OR row_active.customer_city IS DISTINCT FROM rec.customer_city
                   OR row_active.customer_postal_code IS DISTINCT FROM rec.customer_postal_code
                   OR row_active.customer_street_name IS DISTINCT FROM rec.customer_street_name
                   OR row_active.customer_building_number IS DISTINCT FROM rec.customer_building_number

                   OR row_active.customer_telephone IS DISTINCT FROM rec.customer_telephone
                   OR row_active.customer_email IS DISTINCT FROM rec.customer_email
            THEN
                    rows_changed := rows_changed + 1;


                    IF row_active.start_dt=CURRENT_DATE THEN
                        UPDATE bl_dm.dim_customers_scd c
                        SET customer_name_surname = rec.customer_name_surname,

                            customer_country=rec.customer_country,
                            customer_state=rec.customer_state,
                            customer_city=rec.customer_city,
                            customer_postal_code=rec.customer_postal_code,
                            customer_street_name=rec.customer_street_name,
                            customer_building_number=rec.customer_building_number,

                            customer_telephone = rec.customer_telephone,
                            customer_email = rec.customer_email,
                            ta_update_dt = CURRENT_DATE
                        WHERE c.customer_surr_id = row_active.customer_surr_id;

                        GET DIAGNOSTICS v_row_count = ROW_COUNT;

                        rows_affected := rows_affected + v_row_count;
                        changed:=TRUE;
                    ELSE
                        UPDATE bl_dm.dim_customers_scd d
                        SET is_active=FALSE,
                            end_dt=CURRENT_DATE-1,
                            ta_update_dt=CURRENT_DATE
                        WHERE d.customer_surr_id = row_active.customer_surr_id;

                        GET DIAGNOSTICS v_row_count = ROW_COUNT;

                        rows_affected := rows_affected + v_row_count;

                        INSERT INTO bl_dm.dim_customers_scd
                        (
                            customer_src_id,
                            customer_name_surname,

                            customer_country,
                            customer_state,
                            customer_city,
                            customer_postal_code,
                            customer_street_name,
                            customer_building_number,
                            customer_email,
                            customer_telephone,


                            source_system,
                            source_entity,
                            is_active,
                            start_dt,
                            end_dt,
                            ta_insert_dt,
                            ta_update_dt
                        )
                        VALUES
                        (
                            rec.customer_src_id,
                            rec.customer_name_surname,

                            rec.customer_country,
                            rec.customer_state,
                            rec.customer_city,
                            rec.customer_postal_code,
                            rec.customer_street_name,
                            rec.customer_building_number,

                            rec.customer_email,
                            rec.customer_telephone,


                            'bl_3nf',
                            'ce_customers_scd',

                            TRUE,
                            CURRENT_DATE,
                            DATE '9999-12-31',

                            CURRENT_DATE,
                            CURRENT_DATE
                        );
                        GET DIAGNOSTICS v_row_count = ROW_COUNT;

                        rows_affected := rows_affected + v_row_count;
                        rows_inserted := rows_inserted + v_row_count;
                        changed:=TRUE;

                    end if;
            END IF;
        END LOOP;

    IF changed THEN
        RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted %, rows changed: %', procedure_name, rows_affected, rows_inserted,rows_changed;
        CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);
    ELSE
        RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted %', procedure_name, rows_affected, rows_inserted;
        CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);
    END IF;


    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'procedure % not finished %,%',
                procedure_name,SQLSTATE,SQLERRM;

            CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
    RAISE;

    END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.dim_employees_scd_insert()
LANGUAGE plpgsql
AS
$$
    DECLARE
        procedure_name TEXT :='cl_sales.dim_employees_scd_insert';

        rows_affected INT := 0;
        rows_changed INT := 0;
        rows_inserted INT := 0;

        v_row_count INT := 0;

        row_active RECORD;
        changed BOOLEAN:= FALSE;


        bound_cur cursor for
            SELECT DISTINCT
                employee_src_id, employee_name_surname, is_active, start_dt, end_dt, source_system, source_entity, ta_insert_dt, ta_update_dt
            FROM bl_3nf.ce_employees_scd
            WHERE is_active=TRUE;


        rec record;


    BEGIN

        FOR rec IN bound_cur LOOP

            SELECT *
            INTO row_active
            FROM bl_dm.dim_employees_scd c_check
            WHERE c_check.employee_src_id=rec.employee_src_id
            AND c_check.is_active=TRUE;


            IF NOT FOUND THEN

                INSERT INTO bl_dm.dim_employees_scd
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
                    VALUES
                    (
                        rec.employee_src_id,
                        rec.employee_name_surname,

                        'bl_3nf',
                        'ce_employees_scd',

                        TRUE,
                        CURRENT_DATE,
                        DATE '9999-12-31',

                        CURRENT_DATE,
                        CURRENT_DATE
                    )ON CONFLICT(source_system, source_entity, employee_src_id, start_dt) DO NOTHING;

                    GET DIAGNOSTICS v_row_count = ROW_COUNT;

                    rows_affected := rows_affected + v_row_count;
                    rows_inserted := rows_inserted + v_row_count;

            ELSIF  row_active.employee_name_surname IS DISTINCT FROM rec.employee_name_surname
            THEN
                    rows_changed := rows_changed + 1;


                    IF row_active.start_dt=CURRENT_DATE THEN
                        UPDATE bl_dm.dim_employees_scd c
                        SET employee_name_surname = rec.employee_name_surname,

                            ta_update_dt = CURRENT_DATE
                        WHERE c.employee_surr_id= row_active.employee_surr_id;

                        GET DIAGNOSTICS v_row_count = ROW_COUNT;

                        rows_affected := rows_affected + v_row_count;
                        changed:=TRUE;
                    ELSE
                        UPDATE bl_dm.dim_employees_scd d
                        SET is_active=FALSE,
                            end_dt=CURRENT_DATE-1,
                            ta_update_dt=CURRENT_DATE
                        WHERE d.employee_surr_id = row_active.employee_surr_id;

                        GET DIAGNOSTICS v_row_count = ROW_COUNT;

                        rows_affected := rows_affected + v_row_count;

                        INSERT INTO bl_dm.dim_employees_scd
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
                        VALUES
                        (
                            rec.employee_src_id,
                            rec.employee_name_surname,


                            'bl_3nf',
                            'ce_employees_scd',

                            TRUE,
                            CURRENT_DATE,
                            DATE '9999-12-31',

                            CURRENT_DATE,
                            CURRENT_DATE
                        );
                        GET DIAGNOSTICS v_row_count = ROW_COUNT;

                        rows_affected := rows_affected + v_row_count;
                        rows_inserted := rows_inserted + v_row_count;
                        changed:=TRUE;

                    end if;
            END IF;
        END LOOP;

    IF changed THEN
        RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted %, rows changed: %', procedure_name, rows_affected, rows_inserted,rows_changed;
        CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);
    ELSE
        RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted %', procedure_name, rows_affected, rows_inserted;
        CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);
    END IF;


    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'procedure % not finished %,%',
                procedure_name,SQLSTATE,SQLERRM;

            CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
    RAISE;

    END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.fct_sales_dd_insert()
LANGUAGE plpgsql
AS
$$
DECLARE
    procedure_name TEXT := 'cl_sales.fct_sales_dd_insert';

    rows_affected INT := 0;
    rows_inserted INT := 0;

    v_row_count INT := 0;

    bound_cur CURSOR FOR
          SELECT DISTINCT
            s.sale_src_id,
            s.reduction_percent,
            s.commission_rate,
            s.commission_earned,
            s.income,
            s.transaction_dt,

            COALESCE(cd.customer_surr_id, -1) AS customer_surr_id,
            COALESCE(ed.employee_surr_id, -1) AS employee_surr_id,
            COALESCE(pd.payment_surr_id, -1) AS payment_surr_id,
            COALESCE(dc.car_surr_id, -1) AS car_surr_id,
            COALESCE(dds.dealer_surr_id, -1) AS dealer_surr_id,

            s.source_system,
            s.source_entity

        FROM bl_3nf.ce_sales s

        LEFT JOIN bl_3nf.ce_customers_scd cn
            ON cn.customer_id = s.customer_id
           AND cn.is_active = TRUE
        LEFT JOIN bl_dm.dim_customers_scd cd
            ON cd.customer_src_id = cn.customer_src_id
           AND cd.is_active = TRUE


        LEFT JOIN bl_3nf.ce_employees_scd en
            ON en.employee_id = s.employee_id
           AND en.is_active = TRUE
        LEFT JOIN bl_dm.dim_employees_scd ed
            ON ed.employee_src_id = en.employee_src_id
           AND ed.is_active = TRUE


        LEFT JOIN bl_3nf.ce_payment_methods cpm
            ON cpm.payment_method_id = s.payment_method_id
        LEFT JOIN bl_3nf.ce_sales_channels csc
            ON csc.sales_channel_id = s.sales_channel_id
        LEFT JOIN bl_dm.dim_payments pd
            ON pd.payment_src_id = cpm.payment_method_src_id
           AND pd.sales_channel_src_id = csc.sales_channel_src_id


        LEFT JOIN bl_3nf.ce_cars cc
            ON cc.car_id = s.car_id
        LEFT JOIN bl_dm.dim_cars dc
            ON dc.car_src_id = cc.car_src_id


        LEFT JOIN bl_3nf.ce_dealers_scd cds
            ON cds.dealer_id = s.dealer_id
           AND cds.is_active = TRUE
        LEFT JOIN bl_dm.dim_dealers_scd dds
            ON dds.dealer_src_id = cds.dealer_src_id
           AND dds.is_active = TRUE;

    rec RECORD;

BEGIN

    FOR rec IN bound_cur LOOP

        INSERT INTO bl_dm.fct_sales_dd
        (
            transaction_src_id,
            reduction_percent,
            commission_rate,
            commission_earned,
            income,
            transaction_dt,

            customer_surr_id,
            employee_surr_id,
            payment_surr_id,
            car_surr_id,
            dealer_surr_id,

            source_system,
            source_entity,

            ta_insert_dt,
            ta_update_dt
        )
        VALUES
        (
            rec.sale_src_id,
            rec.reduction_percent,
            rec.commission_rate,
            rec.commission_earned,
            rec.income,
            rec.transaction_dt,

            rec.customer_surr_id,
            rec.employee_surr_id,
            rec.payment_surr_id,
            rec.car_surr_id,
            rec.dealer_surr_id,

            'bl_3nf',
            'ce_sales',

            CURRENT_DATE,
            CURRENT_DATE
        )
        ON CONFLICT ON CONSTRAINT uq_fct_sales_dd_src
        DO NOTHING;

        GET DIAGNOSTICS v_row_count = ROW_COUNT;

        rows_affected := rows_affected + v_row_count;
        rows_inserted := rows_inserted + v_row_count;

    END LOOP;

    RAISE NOTICE
        'procedure % finished, rows affected: %, rows inserted %',
        procedure_name,
        rows_affected,
        rows_inserted;

    CALL cl_sales.logger(
        procedure_name,
        rows_affected,
        'SUCCESSFUL INSERT, rows inserted: ' || rows_inserted,
        TRUE
    );

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'procedure % not finished %, %',
            procedure_name,
            SQLSTATE,
            SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || '    sql error: ' || SQLERRM,
            FALSE
        );

        RAISE;

END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.dim_time_day()
LANGUAGE plpgsql
AS
    $$
BEGIN
    INSERT INTO bl_dm.dim_time_day
WITH cals AS (
    SELECT
        dt::date AS transaction_dt,
        ((row_number() OVER () + 5) % 7) + 1 AS day_of_week_number,
        extract(DAY FROM dt) AS day_of_month,
        extract(MONTH FROM dt) as month_value,
        extract(QUARTER FROM dt) as quarter,
        extract(YEAR FROM dt) as year,
        extract(WEEK FROM dt) as week_number
    FROM generate_series('2022-05-01'::date, '2023-05-01'::date, '1 day'::interval) AS dt)
    SELECT transaction_dt, day_of_week_number,
    --weekday deiscription
            CASE
                WHEN day_of_week_number=1 THEN 'monday'
                WHEN day_of_week_number=2 THEN 'tuesday'
                WHEN day_of_week_number=3 THEN 'wednesday'
                WHEN day_of_week_number=4 THEN 'thursday'
                WHEN day_of_week_number=5 THEN 'friday'
                WHEN day_of_week_number=6 THEN 'saturday'
                WHEN day_of_week_number=7 THEN 'sunday'
            END AS day_of_week_desc,
    --weekend flag
           CASE
               WHEN day_of_week_number > 5 THEN TRUE ELSE FALSE
            END AS weekend_flag
    ,week_number, day_of_month, month_value,
     --month description
            CASE
                WHEN month_value=1 THEN 'january'
                WHEN month_value=2 THEN 'february'
                WHEN month_value=3 THEN 'march'
                WHEN month_value=4 THEN 'april'
                WHEN month_value=5 THEN 'may'
                WHEN month_value=6 THEN 'june'
                WHEN month_value=7 THEN 'july'
                WHEN month_value=8 THEN 'august'
                WHEN month_value=9 THEN 'september'
                WHEN month_value=10 THEN 'october'
                WHEN month_value=11 THEN 'november'
                WHEN month_value=12 THEN 'december'
            END AS month_desc,
            quarter,
            CASE
                WHEN quarter=1 THEN 'Q1'
                WHEN quarter=2 THEN 'Q2'
                WHEN quarter=3 THEN 'Q3'
                WHEN quarter=4 THEN 'Q4'
            END AS quarter_desc, year
FROM cals
    ON CONFLICT (transaction_dt) DO NOTHING;


END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.fct_sales_dd_insert_partitions()
LANGUAGE plpgsql
AS
$$
DECLARE
    procedure_name TEXT := 'cl_sales.fct_sales_dd_insert';

    rows_affected INT := 0;
    rows_inserted INT := 0;

    v_row_count INT := 0;

    max_date date;

    p_month_to date;
    p_month_from date;

    bound_cur CURSOR (p_month_from date, p_month_to date) FOR
          SELECT DISTINCT
            s.sale_src_id,
            s.reduction_percent,
            s.commission_rate,
            s.commission_earned,
            s.income,
            s.transaction_dt,

            COALESCE(cd.customer_surr_id, -1) AS customer_surr_id,
            COALESCE(ed.employee_surr_id, -1) AS employee_surr_id,
            COALESCE(pd.payment_surr_id, -1) AS payment_surr_id,
            COALESCE(dc.car_surr_id, -1) AS car_surr_id,
            COALESCE(dds.dealer_surr_id, -1) AS dealer_surr_id,

            s.source_system,
            s.source_entity

        FROM bl_3nf.ce_sales s

        LEFT JOIN bl_3nf.ce_customers_scd cn
            ON cn.customer_id = s.customer_id
           AND cn.is_active = TRUE
        LEFT JOIN bl_dm.dim_customers_scd cd
            ON cd.customer_src_id = cn.customer_src_id
           AND cd.is_active = TRUE


        LEFT JOIN bl_3nf.ce_employees_scd en
            ON en.employee_id = s.employee_id
           AND en.is_active = TRUE
        LEFT JOIN bl_dm.dim_employees_scd ed
            ON ed.employee_src_id = en.employee_src_id
           AND ed.is_active = TRUE


        LEFT JOIN bl_3nf.ce_payment_methods cpm
            ON cpm.payment_method_id = s.payment_method_id
        LEFT JOIN bl_3nf.ce_sales_channels csc
            ON csc.sales_channel_id = s.sales_channel_id
        LEFT JOIN bl_dm.dim_payments pd
            ON pd.payment_src_id = cpm.payment_method_src_id
           AND pd.sales_channel_src_id = csc.sales_channel_src_id


        LEFT JOIN bl_3nf.ce_cars cc
            ON cc.car_id = s.car_id
        LEFT JOIN bl_dm.dim_cars dc
            ON dc.car_src_id = cc.car_src_id


        LEFT JOIN bl_3nf.ce_dealers_scd cds
            ON cds.dealer_id = s.dealer_id
           AND cds.is_active = TRUE
        LEFT JOIN bl_dm.dim_dealers_scd dds
            ON dds.dealer_src_id = cds.dealer_src_id
           AND dds.is_active = TRUE
        WHERE s.transaction_dt >= p_month_from
        AND s.transaction_dt < p_month_to;

    rec RECORD;


BEGIN

    SELECT MAX(transaction_dt)
    INTO max_date
    FROM bl_3nf.ce_sales;

    p_month_to := (date_trunc('month', max_date) + interval '1 month')::date;

    p_month_from := (p_month_to - interval '3 months')::date;


    CALL cl_sales.partitioning();


    -- doda automatycznie nowe dane do nowych partycji
    FOR rec IN bound_cur(p_month_from,p_month_to) LOOP

        INSERT INTO bl_dm.fct_sales_dd
        (
            transaction_src_id,
            reduction_percent,
            commission_rate,
            commission_earned,
            income,
            transaction_dt,

            customer_surr_id,
            employee_surr_id,
            payment_surr_id,
            car_surr_id,
            dealer_surr_id,

            source_system,
            source_entity,

            ta_insert_dt,
            ta_update_dt
        )
        VALUES
        (
            rec.sale_src_id,
            rec.reduction_percent,
            rec.commission_rate,
            rec.commission_earned,
            rec.income,
            rec.transaction_dt,

            rec.customer_surr_id,
            rec.employee_surr_id,
            rec.payment_surr_id,
            rec.car_surr_id,
            rec.dealer_surr_id,

            'bl_3nf',
            'ce_sales',

            CURRENT_DATE,
            CURRENT_DATE
        )
        ON CONFLICT ON CONSTRAINT uq_fct_sales_dd_src
        DO NOTHING;

        GET DIAGNOSTICS v_row_count = ROW_COUNT;

        rows_affected := rows_affected + v_row_count;
        rows_inserted := rows_inserted + v_row_count;

    END LOOP;

    RAISE NOTICE
        'procedure % finished, rows affected: %, rows inserted %',
        procedure_name,
        rows_affected,
        rows_inserted;

    CALL cl_sales.logger(
        procedure_name,
        rows_affected,
        'SUCCESSFUL INSERT, rows inserted: ' || rows_inserted,
        TRUE
    );

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'procedure % not finished %, %',
            procedure_name,
            SQLSTATE,
            SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || '    sql error: ' || SQLERRM,
            FALSE
        );

        RAISE;

END;
$$;


COMMIT;
