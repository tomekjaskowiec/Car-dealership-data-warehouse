"""Runs the SQL data quality test suite, one file per connection."""
from common import connect, run_file

TEST_FILES = [
    "dq_checks/tests/01_normalisation_tests.sql",
    "dq_checks/tests/02_3nf_dq_tests.sql",
    "dq_checks/tests/03_3nf_scd_tests.sql",
    "dq_checks/tests/04_3nf_integration_tests.sql",
    "dq_checks/tests/05_dm_reconciliation_tests.sql",
    "dq_checks/tests/06_dm_dq_tests.sql",
]


def run_tests():
    failed_tests = []
    passed_tests = []

    for test_file in TEST_FILES:
        conn = None
        try:
            conn = connect(autocommit=True)
            with conn.cursor() as cur:
                run_file(conn, cur, test_file)
            passed_tests.append(test_file)

        except Exception as error:
            failed_tests.append((test_file, str(error)))

        finally:
            if conn is not None:
                conn.close()

    if failed_tests:
        print("Failed tests:")
        for name, error in failed_tests:
            print(f"  {name}: {error}")

    if passed_tests:
        print("Passed tests:")
        for name in passed_tests:
            print(f"  {name}")


if __name__ == "__main__":
    run_tests()
