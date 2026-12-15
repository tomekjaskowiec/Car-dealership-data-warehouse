CREATE OR REPLACE PROCEDURE cl_sales.partition_create(IN p_month date)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_month      date;
    v_table_name text;
BEGIN
    v_month := date_trunc('month', p_month)::date;

    v_table_name := format(
        'fct_sales_dd_%s',
        to_char(v_month, 'YYYY_MM')
    );

    EXECUTE format(
        'CREATE TABLE IF NOT EXISTS bl_dm.%I
         (LIKE bl_dm.fct_sales_dd INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES)',
        v_table_name
    );
END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.partition_attach(IN p_month_to date)
language plpgsql
AS
$$
    DECLARE
    fmonth date;
    partition_name text;


    procedure_name text := 'cl_sales.partition_attach';
    partitions_attached int=0;


    BEGIN

        FOR i IN 1..3 LOOP


            fmonth := (date_trunc('month', p_month_to) - (i * interval '1 month') )::date;


            partition_name := format('fct_sales_dd_%s',to_char(fmonth , 'YYYY_MM'));

            BEGIN
                EXECUTE format(
                        'ALTER TABLE bl_dm.fct_sales_dd
                         ATTACH PARTITION bl_dm.%I
                         FOR VALUES FROM (%L) TO (%L)',
                        partition_name,
                        fmonth,
                        (fmonth + interval '1 month')::date
                    );

                partitions_attached := partitions_attached + 1;

                EXCEPTION
                    WHEN wrong_object_type THEN
                        NULL;

            END;

        end loop;


        CALL cl_sales.logger(
        procedure_name,
        NULL,
        'Attached: ' ||partitions_attached||', range: '||(p_month_to - interval '3 months')::date || ':' || p_month_to,TRUE );


        EXCEPTION
            WHEN others THEN
                 CALL cl_sales.logger(procedure_name,NULL,'ERRORS:'||SQLSTATE||', '||SQLERRM,FALSE );
            RAISE;
    end;

$$;


CREATE OR REPLACE PROCEDURE cl_sales.partition_detach(IN p_month_to date)
LANGUAGE plpgsql
AS
$$
DECLARE

    detach_until date := (date_trunc('month',p_month_to) - interval '3 months')::date;

    fmonth date;

    fpartition_name TEXT;


    procedure_name text :='cl_sales.partition_detach';
    partition_detached_c int :=0;


BEGIN

    SELECT date_trunc('month', MIN(transaction_dt))::date
    INTO fmonth
    FROM bl_3nf.ce_sales;


    WHILE fmonth < detach_until LOOP

        fpartition_name := format('fct_sales_dd_%s',to_char(fmonth, 'YYYY_MM'));

        BEGIN
        EXECUTE format(
            'ALTER TABLE bl_dm.fct_sales_dd
             DETACH PARTITION bl_dm.%I',
            fpartition_name);

        partition_detached_c:=partition_detached_c+1;


        EXCEPTION
            WHEN undefined_table THEN
                NULL;
            END;


        fmonth := (fmonth + interval '1 month')::date;


    END LOOP;


        CALL cl_sales.logger(procedure_name,
        NULL,'Detached: ' || partition_detached_c , TRUE );


        EXCEPTION
            WHEN others THEN
                 CALL cl_sales.logger(procedure_name,NULL,'ERRORS:'||SQLSTATE||', '||SQLERRM,FALSE );
            RAISE;

END;
$$;


CREATE OR REPLACE PROCEDURE cl_sales.partitioning()
Language plpgsql
AS
$$
DECLARE
    month_to date;
    procedure_name text:='cl_sales.partitioning';

BEGIN
    SELECT(date_trunc('month', MAX(transaction_dt))+ interval '1 month')::date
    INTO month_to
    FROM bl_3nf.ce_sales;

    CALL cl_sales.partition_create((month_to - interval '1 month')::date);

    CALL cl_sales.partition_create((month_to - interval '2 months')::date);

    CALL cl_sales.partition_create((month_to - interval '3 months')::date);


    CALL cl_sales.partition_detach(month_to);

    CALL cl_sales.partition_attach(month_to);

     CALL cl_sales.logger(procedure_name,
        NULL,'partitioning finished', TRUE );


        EXCEPTION
            WHEN others THEN
                 CALL cl_sales.logger(procedure_name,NULL,'ERRORS:'||SQLSTATE||', '||SQLERRM,FALSE );
            RAISE;


END;


$$;
