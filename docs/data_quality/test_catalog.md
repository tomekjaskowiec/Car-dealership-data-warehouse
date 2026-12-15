# DQ test catalog

| Code | Test | File | DQ dimension | Severity |
|---|---|---|---|---|
| N1 | deduplication in normalisation functions | `01_normalisation_tests.sql` | uniqueness | major |
| N2 | normalisation and construction of car_src_id and other values | `01_normalisation_tests.sql` | validity | major |
| N3 | handling of missing values | `01_normalisation_tests.sql` | completeness, validity | minor |
| TD1 | business key validation | `02_3nf_dq_tests.sql` | uniqueness | critical |
| TD2 | validation of car prices | `02_3nf_dq_tests.sql` | validity | major |
| TSCD1 | overlapping periods check | `03_3nf_scd_tests.sql` | consistency | critical |
| TSCD2 | scd active flag check | `03_3nf_scd_tests.sql` | uniqueness, consistency | critical |
| TSCD3 | scd valid records check | `03_3nf_scd_tests.sql` | validity | major |
| TI1 | referential integrity testing | `04_3nf_integration_tests.sql` | referential integrity | critical |
| TI2 | sale to customer reference check | `04_3nf_integration_tests.sql` | referential integrity | critical |
| TI3 | sale to car reference check | `04_3nf_integration_tests.sql` | referential integrity | critical |
| RD1 | 3nf to dm reconciliation: car dimension | `05_dm_reconciliation_tests.sql` | completeness, consistency | major |
| DD1 | duplicate key validation | `06_dm_dq_tests.sql` | uniqueness | critical |

Each test raises an exception on failure (`<CODE>: FAIL`) and a notice on success (`<CODE>: SUCCESS`). Tests run inside a transaction that is rolled back.
