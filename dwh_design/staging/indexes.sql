CREATE OR REPLACE PROCEDURE cl_sales.indexes_setup()
LANGUAGE plpgsql
AS
$$
BEGIN
    CREATE INDEX IF NOT EXISTS index_ce_sales_transaction_dt
    ON bl_3nf.ce_sales (transaction_dt);

    CREATE INDEX IF NOT EXISTS index_dim_customers_scd_active_src
    ON bl_dm.dim_customers_scd (customer_src_id)
    WHERE is_active = TRUE;

    CREATE INDEX IF NOT EXISTS index_dim_employees_scd_active_src
    ON bl_dm.dim_employees_scd (employee_src_id)
    WHERE is_active = TRUE;


    CREATE INDEX IF NOT EXISTS index_dim_cars_src
    ON bl_dm.dim_cars (car_src_id);


    --bl_3nf layer
    CREATE INDEX IF NOT EXISTS  index_ce_customers_scd_active_lookup
    ON bl_3nf.ce_customers_scd
    (customer_src_id,source_system,source_entity)WHERE is_active = TRUE;


    CREATE INDEX IF NOT EXISTS  index_ce_employees_scd_active_lookup
    ON bl_3nf.ce_employees_scd
    ( employee_src_id,source_system,source_entity)
    WHERE is_active = TRUE;


END;

$$
