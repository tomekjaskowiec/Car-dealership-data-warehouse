CREATE OR REPLACE PROCEDURE cl_sales.load_dm_master()
LANGUAGE plpgsql
AS $$
DECLARE
    procedure_name TEXT := 'cl_sales.load_dm_master';
BEGIN

    RAISE NOTICE 'DM load process start';

    CALL cl_sales.dim_time_day();

    CALL cl_sales.dim_payments_insert();
    CALL cl_sales.dim_cars_insert();

    CALL cl_sales.dim_customers_scd_insert();
    CALL cl_sales.dim_dealers_scd_insert();
    CALL cl_sales.dim_employees_scd_insert();

    CALL cl_sales.fct_sales_dd_insert_partitions();

    RAISE NOTICE 'DM load process successful';

    CALL cl_sales.logger(procedure_name, NULL,'DM load process successful',TRUE);

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE
            'DM load process failed. SQLSTATE: %, SQLERRM: %',
            SQLSTATE,
            SQLERRM;

       CALL cl_sales.logger(
            procedure_name,
            NULL,
            'DM LOAD FAILED. sql state: ' || SQLSTATE || ' sql error: ' || SQLERRM,
            FALSE
        );

        RAISE;

END;
$$;
