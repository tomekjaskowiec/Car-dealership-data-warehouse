BEGIN;


CREATE TABLE IF NOT EXISTS cl_sales.log_table
(
    procedure_number serial primary key,
    date_time TIMESTAMP,
    procedure_name text,
    rows_affected INT,
    message TEXT,
    success bool

);

CREATE OR REPLACE PROCEDURE cl_sales.logger
    (procedure_name_l TEXT, rows_affected_l INT, message_l TEXT, success_l bool)
    language plpgsql
    AS
    $$
    DECLARE
        date_time_l TIMESTAMP := CURRENT_TIMESTAMP;
    BEGIN
        INSERT INTO cl_sales.log_table (date_time, procedure_name, rows_affected, message, success)
        VALUES (date_time_l, procedure_name_l, rows_affected_l, message_l,  success_l);


    END;
    $$;


COMMIT;
