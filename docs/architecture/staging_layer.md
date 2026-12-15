Staging area\`s main principal is to clean and make data useful and ready before loading it to 3NF layer. It us build to temporarily store source data. In staging area, we implement methods such a deduplication, null handling or changing data types.

Staging area implements a copy of original source data, it make it easier to view and reload data if necessary.

In general it provide consistency and correctness of source data and it is moment which separate raw data from business models, without it fixes would have to be made in 3NF schema which would make process too complex.

My staging layer consists of DDL and DML scripts which builds external and source tables. It provides simple cleansing and standardization of rows and basic deduplication concepts such as mapping tables for customers and employees.


## Note on experimental dedup tables

`source_tables.sql` originally contained a set of experimental deduplication and mapping tables
(`cl_*_dedup`, `cl_*_map`). They duplicated the logic of the `cl_*_norm()` functions and the
`DML_3NF` procedures and were removed from the script. The staging layer now builds
`sa_sales.src_*`, `cl_sales.cl_sales_base_norm` and `cl_sales.cl_sales_base_dedup`; normalization
of individual entities is done by the functions in `etl_pipeline/bl_3nf/dml_3nf_functions.sql`.
