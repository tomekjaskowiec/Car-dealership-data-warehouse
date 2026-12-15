BEGIN;


CREATE OR REPLACE PROCEDURE cl_sales.ce_payment_methods_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT :='cl_sales.ce_payment_methods_insert';

BEGIN
    FOR res IN SELECT * FROM cl_sales.cl_payment_methods_norm()
    LOOP
        INSERT INTO bl_3nf.ce_payment_methods
        (payment_method_src_id, payment_method_name,
         source_system, source_entity,
         ta_insert_dt, ta_update_dt)
        VALUES
        (
         res.payment_method_src_id,
         res.payment_method_name,
         res.source_system,
         res.source_entity,
         CURRENT_DATE,
         CURRENT_DATE
        )ON CONFLICT (source_system, source_entity, payment_method_src_id)
        DO NOTHING;
        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    end loop;


    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;

    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);


EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
        RAISE;
END;


$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_sales_channels_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT :='cl_sales.ce_sales_channels_insert';

BEGIN
    FOR res IN SELECT * FROM cl_sales.cl_sales_channels_norm()
    LOOP
        INSERT INTO bl_3nf.ce_sales_channels
        ( sales_channel_src_id, sales_channel_name,
         source_system, source_entity,
         ta_insert_dt, ta_update_dt)
        VALUES
        (
         res.sales_channel_src_id,
         res.sales_channel_name,
         res.source_system,
         res.source_entity,
         CURRENT_DATE,
         CURRENT_DATE
        )ON CONFLICT (source_system, source_entity, sales_channel_src_id)
        DO NOTHING;
        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    end loop;


    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;

    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);


EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
        RAISE;
END;


$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_countries_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT :='cl_sales.ce_countries_insert';

BEGIN
    FOR res IN SELECT * FROM cl_sales.cl_countries_norm()
    LOOP
        INSERT INTO bl_3nf.ce_countries
        (country_name,
         ta_insert_dt, ta_update_dt)
        VALUES
        (
         res.country_name,
         CURRENT_DATE,
         CURRENT_DATE
        )ON CONFLICT (country_name)
        DO NOTHING;
        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    end loop;


    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;

    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);


EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
        RAISE;
END;

$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_states_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT :='cl_sales.ce_states_insert';

BEGIN
    FOR res IN SELECT DISTINCT
    state_name,
    COALESCE(country.country_id,-1) as country_id


    FROM cl_sales.cl_states_norm() state
    LEFT JOIN bl_3nf.ce_countries country ON country.country_name=state.country_name
    LOOP
        INSERT INTO bl_3nf.ce_states
        (state_name, country_id,
         ta_insert_dt, ta_update_dt)
        VALUES
        (
         res.state_name,
         res.country_id,
         CURRENT_DATE,
         CURRENT_DATE
        )ON CONFLICT (state_name, country_id)
        DO NOTHING;
        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    end loop;


    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;

    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);


EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
        RAISE;
END;

$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_cities_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT :='cl_sales.ce_cities_insert';

BEGIN
    FOR res IN SELECT DISTINCT
    city.city_name,
    COALESCE(state.state_id,-1) as state_id


    FROM cl_sales.cl_cities_norm() city
    LEFT JOIN bl_3nf.ce_countries country ON country.country_name=city.country_name
    LEFT JOIN bl_3nf.ce_states state ON state.state_name=city.state_name AND state.country_id=COALESCE(country.country_id,-1)
    LOOP
        INSERT INTO bl_3nf.ce_cities
        (city_name,state_id,
         ta_insert_dt, ta_update_dt)
        VALUES
        (
         res.city_name,
         res.state_id,
         CURRENT_DATE,
         CURRENT_DATE
        )ON CONFLICT (city_name, state_id)
        DO NOTHING;
        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    END LOOP;


    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;
    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;


         CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
        RAISE;
END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_postal_codes_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT := 'cl_sales.ce_postal_codes_insert';
BEGIN

    FOR res IN
        SELECT DISTINCT
            pc.postal_code,
            COALESCE(city.city_id,-1) as city_id
        FROM cl_sales.cl_postal_codes_norm() pc
        LEFT JOIN bl_3nf.ce_countries country
            ON country.country_name = pc.country_name
        LEFT JOIN bl_3nf.ce_states state
            ON state.state_name = pc.state_name
           AND state.country_id = COALESCE(country.country_id,-1)
        LEFT JOIN bl_3nf.ce_cities city
            ON city.city_name = pc.city_name
           AND city.state_id = COALESCE(state.state_id,-1)
    LOOP

        INSERT INTO bl_3nf.ce_postal_codes
        (
            postal_code,
            city_id,
            ta_insert_dt,
            ta_update_dt
        )
        VALUES
        (
            res.postal_code,
            res.city_id,
            CURRENT_DATE,
            CURRENT_DATE
        )
        ON CONFLICT (postal_code, city_id)
        DO NOTHING;

        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    END LOOP;

    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;

    CALL cl_sales.logger(
        procedure_name,
        rows_affected,
        'SUCCESSFUL INSERT',
        TRUE
    );

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,
            FALSE
        );
        RAISE;
END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_address_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT := 'cl_sales.ce_address_insert';
BEGIN

    FOR res IN
        SELECT DISTINCT
            ad.street_name,
            ad.building_number,
            COALESCE(pc.postal_code_id,-1) as postal_code_id,
            ad.source_system,
            ad.source_entity
        FROM cl_sales.cl_address_norm() ad
        LEFT JOIN bl_3nf.ce_countries country
            ON country.country_name = ad.country_name
        LEFT JOIN bl_3nf.ce_states state
            ON state.state_name = ad.state_name
           AND state.country_id = COALESCE(country.country_id,-1)
        LEFT JOIN bl_3nf.ce_cities city
            ON city.city_name = ad.city_name
           AND city.state_id = COALESCE(state.state_id,-1)
        LEFT JOIN bl_3nf.ce_postal_codes pc
            ON pc.postal_code = ad.postal_code
           AND pc.city_id = COALESCE(city.city_id,-1)
    LOOP

        INSERT INTO bl_3nf.ce_address
        (
            street_name,
            building_number,
            postal_code_id,
            source_system,
            source_entity,
            ta_insert_dt,
            ta_update_dt
        )
        VALUES
        (
            res.street_name,
            res.building_number,
            res.postal_code_id,
            res.source_system,
            res.source_entity,
            CURRENT_DATE,
            CURRENT_DATE
        )
        ON CONFLICT (street_name, building_number, postal_code_id)
        DO NOTHING;

        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;


    END LOOP;

    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;


    CALL cl_sales.logger(
        procedure_name,
        rows_affected,
        'SUCCESSFUL INSERT',
        TRUE
    );

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,
            FALSE
        );
        RAISE;
END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_customer_scd_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    row_active RECORD;

    rows_affected INT := 0;
    rows_changed INT := 0;
    rows_inserted INT := 0;

    v_row_count INT := 0;

    changed BOOLEAN := FALSE;
    procedure_name TEXT := 'cl_sales.ce_customer_scd_insert';
BEGIN

    FOR res IN
        SELECT DISTINCT
            customer.customer_src_id,
            customer.customer_name_surname,
            COALESCE(ad.address_id,-1) AS address_id,
            customer.customer_telephone,
            customer.customer_email,
            customer.source_system,
            customer.source_entity
        FROM cl_sales.cl_customer_scd_norm() customer
        LEFT JOIN bl_3nf.ce_countries country
            ON country.country_name = customer.country_name
        LEFT JOIN bl_3nf.ce_states state
            ON state.state_name = customer.state_name
           AND state.country_id = COALESCE(country.country_id,-1)
        LEFT JOIN bl_3nf.ce_cities city
            ON city.city_name = customer.city_name
           AND city.state_id = COALESCE(state.state_id,-1)
        LEFT JOIN bl_3nf.ce_postal_codes pc
            ON pc.postal_code = customer.postal_code
           AND pc.city_id = COALESCE(city.city_id,-1)
        LEFT JOIN bl_3nf.ce_address ad
            ON ad.street_name = customer.street_name
           AND ad.building_number = customer.building_number
           AND ad.postal_code_id = COALESCE(pc.postal_code_id,-1)
    LOOP

        SELECT *
        INTO row_active
        FROM bl_3nf.ce_customers_scd c_check
        WHERE c_check.customer_src_id = res.customer_src_id
          AND c_check.source_entity = res.source_entity
          AND c_check.source_system = res.source_system
          AND c_check.is_active = TRUE
        LIMIT 1;

        IF NOT FOUND THEN

            INSERT INTO bl_3nf.ce_customers_scd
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
            VALUES
            (
                res.customer_src_id,
                res.customer_name_surname,
                res.address_id,
                res.customer_telephone,
                res.customer_email,
                res.source_system,
                res.source_entity,
                TRUE,
                CURRENT_DATE,
                DATE '9999-12-31',
                CURRENT_DATE,
                CURRENT_DATE
            );

            GET DIAGNOSTICS v_row_count = ROW_COUNT;

            rows_affected := rows_affected + v_row_count;
            rows_inserted := rows_inserted + v_row_count;

        ELSIF row_active.customer_name_surname IS DISTINCT FROM res.customer_name_surname
           OR row_active.address_id IS DISTINCT FROM res.address_id
           OR row_active.customer_telephone IS DISTINCT FROM res.customer_telephone
           OR row_active.customer_email IS DISTINCT FROM res.customer_email
        THEN

            rows_changed := rows_changed + 1;

            IF row_active.start_dt = CURRENT_DATE THEN

                UPDATE bl_3nf.ce_customers_scd c
                SET customer_name_surname = res.customer_name_surname,
                    address_id = res.address_id,
                    customer_telephone = res.customer_telephone,
                    customer_email = res.customer_email,
                    ta_update_dt = CURRENT_DATE
                WHERE c.customer_id = row_active.customer_id;

                GET DIAGNOSTICS v_row_count = ROW_COUNT;

                rows_affected := rows_affected + v_row_count;
                changed := TRUE;

            ELSE

                UPDATE bl_3nf.ce_customers_scd c
                SET is_active = FALSE,
                    end_dt = CURRENT_DATE - 1,
                    ta_update_dt = CURRENT_DATE
                WHERE c.customer_id = row_active.customer_id;

                GET DIAGNOSTICS v_row_count = ROW_COUNT;

                rows_affected := rows_affected + v_row_count;

                INSERT INTO bl_3nf.ce_customers_scd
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
                VALUES
                (
                    res.customer_src_id,
                    res.customer_name_surname,
                    res.address_id,
                    res.customer_telephone,
                    res.customer_email,
                    res.source_system,
                    res.source_entity,
                    TRUE,
                    CURRENT_DATE,
                    DATE '9999-12-31',
                    CURRENT_DATE,
                    CURRENT_DATE
                );

                GET DIAGNOSTICS v_row_count = ROW_COUNT;

                rows_affected := rows_affected + v_row_count;
                rows_inserted := rows_inserted + v_row_count;
                changed := TRUE;

            END IF;

        END IF;

    END LOOP;

    IF changed THEN
        RAISE NOTICE
            'procedure % finished, rows affected: %, rows inserted %, rows changed: %',
            procedure_name,
            rows_affected,
            rows_inserted,
            rows_changed;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'SUCCESSFUL SCD LOAD, rows inserted: ' || rows_inserted ||
            ', rows changed: ' || rows_changed,
            TRUE
        );
    ELSE
        RAISE NOTICE
            'procedure % finished, rows affected: %, rows inserted %',
            procedure_name,
            rows_affected,
            rows_inserted;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'SUCCESSFUL SCD LOAD, rows inserted: ' || rows_inserted,
            TRUE
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'procedure % not finished. SQLSTATE: %, SQLERRM: %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,
            FALSE
        );
        RAISE;
END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_brands_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;

    procedure_name TEXT :='cl_sales.ce_brands_inser' ||
                          't';

BEGIN
    FOR res IN SELECT DISTINCT
    brand_name


    FROM cl_sales.cl_brands_norm()

    LOOP
        INSERT INTO bl_3nf.ce_brands
        (brand_name,
         ta_insert_dt, ta_update_dt)
        VALUES
        (
         res.brand_name,
         CURRENT_DATE,
         CURRENT_DATE
        )ON CONFLICT (brand_name)
        DO NOTHING;

        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    END LOOP;


    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;
    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;


         CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
        RAISE;
END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_models_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT :='cl_sales.ce_models_insert';

BEGIN
    FOR res IN SELECT DISTINCT
    model_name, COALESCE(brand.brand_id,-1) as brand_id


    FROM cl_sales.cl_models_norm() model
    LEFT JOIN bl_3nf.ce_brands brand ON brand.brand_name=model.brand_name

    LOOP
        INSERT INTO bl_3nf.ce_models
        (model_name, brand_id,
         ta_insert_dt, ta_update_dt)
        VALUES
        (
         res.model_name, res.brand_id,
         CURRENT_DATE,
         CURRENT_DATE
        )ON CONFLICT (model_name,brand_id)
        DO NOTHING;

        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    END LOOP;


    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;
    CALL cl_sales.logger(procedure_name,rows_affected, 'SUCCESSFUL INSERT', true);

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'procedure % not finished %, %',
            procedure_name, SQLSTATE, SQLERRM;


         CALL cl_sales.logger(procedure_name,rows_affected, 'sql state: '||SQLSTATE||'    sql error: '||SQLERRM, false);
        RAISE;
END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_cars_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT := 'cl_sales.ce_cars_insert';
BEGIN

    FOR res IN
        SELECT DISTINCT
            car.car_src_id,
            COALESCE(model.model_id,-1) as model_id,
            car.car_year,
            car.price,
            car.source_system,
            car.source_entity
        FROM cl_sales.cl_cars_norm() car
        LEFT JOIN bl_3nf.ce_brands brand
            ON brand.brand_name = car.brand_name
        LEFT JOIN bl_3nf.ce_models model
            ON model.model_name = car.model_name
           AND model.brand_id = COALESCE(brand.brand_id,-1)
    LOOP

        INSERT INTO bl_3nf.ce_cars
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
        VALUES
        (
            res.car_src_id,
            res.model_id,
            res.car_year,
            res.price,
            res.source_system,
            res.source_entity,
            CURRENT_DATE,
            CURRENT_DATE
        )
        ON CONFLICT (source_system, source_entity, car_src_id)
        DO NOTHING;

        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;


    END LOOP;

    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;

    CALL cl_sales.logger(
        procedure_name,
        rows_affected,
        'SUCCESSFUL INSERT',
        TRUE
    );

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'procedure % not finished. SQLSTATE: %, SQLERRM: %',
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


CREATE OR REPLACE PROCEDURE cl_sales.ce_dealers_scd_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    row_active RECORD;
    rows_affected INT := 0;
    rows_changed INT := 0;
    rows_inserted INT := 0;

    v_row_count INT := 0;
    changed BOOLEAN := FALSE;
    procedure_name TEXT := 'cl_sales.ce_dealers_scd_insert';
BEGIN

    FOR res IN
        SELECT DISTINCT
            dealer.dealer_src_id,
            dealer.dealer_name,
            dealer.source_system,
            dealer.source_entity
        FROM cl_sales.cl_dealers_norm() dealer
        ORDER BY
        dealer.source_system,
        dealer.source_entity,
        dealer.dealer_src_id,
        dealer.dealer_name
    LOOP

        SELECT *
        INTO row_active
        FROM bl_3nf.ce_dealers_scd c_check
        WHERE c_check.dealer_src_id = res.dealer_src_id
          AND c_check.source_system = res.source_system
          AND c_check.source_entity = res.source_entity
          AND c_check.is_active = TRUE
        LIMIT 1;

        IF NOT FOUND THEN

            INSERT INTO bl_3nf.ce_dealers_scd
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
                res.dealer_src_id,
                res.dealer_name,
                res.source_system,
                res.source_entity,
                TRUE,
                CURRENT_DATE,
                DATE '9999-12-31',
                CURRENT_DATE,
                CURRENT_DATE
            );

            GET DIAGNOSTICS v_row_count = ROW_COUNT;

            rows_affected := rows_affected + v_row_count;
            rows_inserted := rows_inserted + v_row_count;

        ELSIF row_active.dealer_name IS DISTINCT FROM res.dealer_name THEN
            rows_changed := rows_changed + 1;

            IF row_active.start_dt = CURRENT_DATE THEN

                UPDATE bl_3nf.ce_dealers_scd d
                SET dealer_name = res.dealer_name,
                    ta_update_dt = CURRENT_DATE
                WHERE d.dealer_id = row_active.dealer_id;

                GET DIAGNOSTICS v_row_count = ROW_COUNT;

                rows_affected := rows_affected + v_row_count;
                changed := TRUE;

            ELSE

                UPDATE bl_3nf.ce_dealers_scd d
                SET is_active = FALSE,
                    end_dt = CURRENT_DATE - 1,
                    ta_update_dt = CURRENT_DATE
                WHERE d.dealer_id = row_active.dealer_id;

                GET DIAGNOSTICS v_row_count = ROW_COUNT;

                rows_affected := rows_affected + v_row_count;

                INSERT INTO bl_3nf.ce_dealers_scd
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
                    res.dealer_src_id,
                    res.dealer_name,
                    res.source_system,
                    res.source_entity,
                    TRUE,
                    CURRENT_DATE,
                    DATE '9999-12-31',
                    CURRENT_DATE,
                    CURRENT_DATE
                );

                GET DIAGNOSTICS v_row_count = ROW_COUNT;

                rows_affected := rows_affected + v_row_count;
                rows_inserted := rows_inserted + v_row_count;
                changed := TRUE;

            END IF;

        END IF;

    END LOOP;

    IF changed THEN
        RAISE NOTICE
            'procedure % finished, rows affected: %, rows inserted %, rows changed: %',
            procedure_name,
            rows_affected,
            rows_inserted,
            rows_changed;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'SUCCESSFUL SCD LOAD, rows inserted: ' || rows_inserted ||
            ', rows changed: ' || rows_changed,
            TRUE
        );
    ELSE
        RAISE NOTICE
            'procedure % finished, rows affected: %, rows inserted %',
            procedure_name,
            rows_affected,
            rows_inserted;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'SUCCESSFUL SCD LOAD, rows inserted: ' || rows_inserted,
            TRUE
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'procedure % not finished. SQLSTATE: %, SQLERRM: %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,
            FALSE
        );
        RAISE;

END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_employees_scd_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    row_active RECORD;

    rows_affected INT := 0;
    rows_changed INT := 0;
    rows_inserted INT := 0;

    v_row_count INT := 0;

    changed BOOLEAN := FALSE;
    procedure_name TEXT := 'cl_sales.ce_employees_scd_insert';
BEGIN

    FOR res IN
        SELECT DISTINCT
            employee.employee_src_id,
            employee.employee_name_surname,
            employee.source_system,
            employee.source_entity
        FROM cl_sales.cl_employees_norm() employee
    LOOP

        SELECT *
        INTO row_active
        FROM bl_3nf.ce_employees_scd e_check
        WHERE e_check.employee_src_id = res.employee_src_id
          AND e_check.source_system = res.source_system
          AND e_check.source_entity = res.source_entity
          AND e_check.is_active = TRUE
        LIMIT 1;

        IF NOT FOUND THEN

            INSERT INTO bl_3nf.ce_employees_scd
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
                res.employee_src_id,
                res.employee_name_surname,
                res.source_system,
                res.source_entity,
                TRUE,
                CURRENT_DATE,
                DATE '9999-12-31',
                CURRENT_DATE,
                CURRENT_DATE
            );

            GET DIAGNOSTICS v_row_count = ROW_COUNT;

            rows_affected := rows_affected + v_row_count;
            rows_inserted := rows_inserted + v_row_count;

        ELSIF row_active.employee_name_surname IS DISTINCT FROM res.employee_name_surname THEN
        rows_changed := rows_changed + 1;
    IF row_active.start_dt = CURRENT_DATE THEN

        UPDATE bl_3nf.ce_employees_scd e
        SET employee_name_surname = res.employee_name_surname,
            ta_update_dt = CURRENT_DATE
        WHERE e.employee_id = row_active.employee_id;

        GET DIAGNOSTICS v_row_count = ROW_COUNT;

        rows_affected := rows_affected + v_row_count;
        changed := TRUE;
    ELSE

        UPDATE bl_3nf.ce_employees_scd e
        SET is_active = FALSE,
            end_dt = CURRENT_DATE - 1,
            ta_update_dt = CURRENT_DATE
        WHERE e.employee_id = row_active.employee_id;

        GET DIAGNOSTICS v_row_count = ROW_COUNT;

        rows_affected := rows_affected + v_row_count;

        INSERT INTO bl_3nf.ce_employees_scd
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
            res.employee_src_id,
            res.employee_name_surname,
            res.source_system,
            res.source_entity,
            TRUE,
            CURRENT_DATE,
            DATE '9999-12-31',
            CURRENT_DATE,
            CURRENT_DATE
        );

        GET DIAGNOSTICS v_row_count = ROW_COUNT;

        rows_affected := rows_affected + v_row_count;
        rows_inserted := rows_inserted + v_row_count;
        changed := TRUE;
        END IF;

        END IF;

    END LOOP;

    IF changed THEN
        RAISE NOTICE
            'procedure % finished, rows affected: %, rows inserted %, rows changed: %',
            procedure_name,
            rows_affected,
            rows_inserted,
            rows_changed;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'SUCCESSFUL SCD LOAD, rows inserted: ' || rows_inserted ||
            ', rows changed: ' || rows_changed,
            TRUE
        );
    ELSE
        RAISE NOTICE
            'procedure % finished, rows affected: %, rows inserted %',
            procedure_name,
            rows_affected,
            rows_inserted;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'SUCCESSFUL SCD LOAD, rows inserted: ' || rows_inserted,
            TRUE
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'procedure % not finished. SQLSTATE: %, SQLERRM: %',
            procedure_name, SQLSTATE, SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,
            FALSE
        );
        RAISE;

END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.ce_sales_insert()
LANGUAGE plpgsql
AS $$
DECLARE
    res RECORD;
    v_rows INT := 0;
    rows_affected INT := 0;
    rows_inserted INT := 0;
    procedure_name TEXT := 'cl_sales.ce_sales_insert';
BEGIN

            FOR res IN
            SELECT DISTINCT
                sale.sale_src_id,
                sale.reduction_percent,
                sale.commission_rate,
                sale.commission_earned,
                sale.income,
                sale.transaction_dt,

                COALESCE(customer.customer_id, -1) AS customer_id,
                COALESCE(employee.employee_id, -1) AS employee_id,
                COALESCE(pm.payment_method_id, -1) AS payment_method_id,
                COALESCE(sc.sales_channel_id, -1) AS sales_channel_id,
                COALESCE(dealer.dealer_id, -1) AS dealer_id,
                COALESCE(car.car_id, -1) AS car_id,

                sale.source_system,
                sale.source_entity

            FROM cl_sales.cl_sales_norm() sale

            LEFT JOIN bl_3nf.ce_customers_scd customer
                ON customer.customer_src_id = sale.customer_src_id
               AND customer.source_system = sale.source_system
               AND customer.source_entity = sale.source_entity
               AND customer.is_active = TRUE

            LEFT JOIN bl_3nf.ce_employees_scd employee
                ON employee.employee_src_id = sale.employee_src_id
               AND employee.source_system = sale.source_system
               AND employee.source_entity = sale.source_entity
               AND employee.is_active = TRUE

            LEFT JOIN bl_3nf.ce_payment_methods pm
                ON pm.payment_method_src_id = sale.payment_method_src_id
               AND pm.source_system = sale.source_system
               AND pm.source_entity = sale.source_entity

            LEFT JOIN bl_3nf.ce_sales_channels sc
                ON sc.sales_channel_src_id = sale.sales_channel_src_id
               AND sc.source_system = sale.source_system
               AND sc.source_entity = sale.source_entity

            LEFT JOIN bl_3nf.ce_dealers_scd dealer
                ON dealer.dealer_src_id = sale.dealer_src_id
               AND dealer.source_system = sale.source_system
               AND dealer.source_entity = sale.source_entity
               AND dealer.is_active = TRUE

            LEFT JOIN bl_3nf.ce_cars car
                ON car.car_src_id = sale.car_src_id
               AND car.source_system = sale.source_system
               AND car.source_entity = sale.source_entity
        LOOP

        INSERT INTO bl_3nf.ce_sales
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
        VALUES
        (
            res.sale_src_id,
            res.reduction_percent,
            res.commission_rate,
            res.commission_earned,
            res.income,
            res.transaction_dt,
            res.customer_id,
            res.employee_id,
            res.payment_method_id,
            res.sales_channel_id,
            res.dealer_id,
            res.car_id,
            res.source_system,
            res.source_entity,
            CURRENT_DATE,
            CURRENT_DATE
        )
        ON CONFLICT (source_system, source_entity, sale_src_id)
        DO NOTHING;

        GET DIAGNOSTICS v_rows = ROW_COUNT;

        rows_inserted := rows_inserted + v_rows;
        rows_affected := rows_affected + v_rows;

    END LOOP;

    RAISE NOTICE 'procedure % finished, rows affected: %, rows inserted: %', procedure_name, rows_affected, rows_inserted;

    CALL cl_sales.logger(
        procedure_name,
        rows_affected,
        'SUCCESSFUL INSERT',
        TRUE
    );

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'procedure % not finished. SQLSTATE: %, SQLERRM: %',
            procedure_name,
            SQLSTATE,
            SQLERRM;

        CALL cl_sales.logger(
            procedure_name,
            rows_affected,
            'sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,
            FALSE
        );
        RAISE;

END;
$$;

COMMIT;
