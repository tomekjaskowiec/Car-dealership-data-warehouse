BEGIN;

CALL cl_sales.load_3nf_master();

COMMIT;


BEGIN;

CALL cl_sales.load_dm_master();


COMMIT;
