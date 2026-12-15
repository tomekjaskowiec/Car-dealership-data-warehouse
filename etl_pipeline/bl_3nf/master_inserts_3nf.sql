CREATE OR REPLACE PROCEDURE cl_sales.load_3nf_master()
LANGUAGE plpgsql
AS $$
DECLARE
    procedure_name TEXT := 'cl_sales.load_3nf_master';
BEGIN

    RAISE NOTICE '3NF load process start';

    CALL cl_sales.ce_payment_methods_insert();
    CALL cl_sales.ce_sales_channels_insert();

    CALL cl_sales.ce_countries_insert();
    CALL cl_sales.ce_states_insert();
    CALL cl_sales.ce_cities_insert();
    CALL cl_sales.ce_postal_codes_insert();
    CALL cl_sales.ce_address_insert();

    CALL cl_sales.ce_customer_scd_insert();

    CALL cl_sales.ce_brands_insert();
    CALL cl_sales.ce_models_insert();
    CALL cl_sales.ce_cars_insert();

    CALL cl_sales.ce_dealers_scd_insert();
    CALL cl_sales.ce_employees_scd_insert();

    CALL cl_sales.ce_sales_insert();

    RAISE NOTICE '3NF load process successful';

    CALL cl_sales.logger(
        procedure_name,
        NULL,
        '3NF load process successful',
        TRUE
    );


    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '3NF load process failed. SQLSTATE: %, SQLERRM: %',  SQLSTATE,SQLERRM;

            CALL cl_sales.logger(procedure_name, 0, '3NF LOAD FAILED. sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,FALSE);
            RAISE;


END;
$$;
