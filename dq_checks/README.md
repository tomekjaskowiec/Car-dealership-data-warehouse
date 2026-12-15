# Data quality checks

SQL tests for the normalisation functions, 3NF layer (business keys, SCD, referential integrity) and the DM layer
(reconciliation, fact uniqueness). Test list: `docs/data_quality/test_catalog.md`.

```bash
python etl_pipeline/run_tests.py
```
