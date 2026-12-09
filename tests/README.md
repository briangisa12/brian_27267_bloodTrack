# Tests and results

Each test script lives here, and its result is in [screenshots/](../screenshots/) (spooled output with the PDB name, user and time, plus SQL Developer screenshots). Run the scripts from the repository root.

## Phase IV – constraints, delete rules, validation

| Script | What it proves | Result |
|---|---|---|
| [phase4/08_constraint_tests.sql](phase4/08_constraint_tests.sql) | Every constraint type rejects bad data (PK, FK, NOT NULL, UNIQUE, CHECK, view CHECK OPTION, READ ONLY); DEFAULT fills values; all constraints ENABLED/VALIDATED | [08_constraint_tests_output.txt](../screenshots/phase4/08_constraint_tests_output.txt) |
| [phase4/09_cascade_tests.sql](phase4/09_cascade_tests.sql) | ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION | [09_cascade_tests_output.txt](../screenshots/phase4/09_cascade_tests_output.txt) |
| [phase4/10_validation.sql](phase4/10_validation.sql) | Row counts staging vs tables, 0 orphans, raw values rebuilt with 0 mismatches | [10_validation_output.txt](../screenshots/phase4/10_validation_output.txt) |

Also: [queries/test_queries.sql](../queries/test_queries.sql) → [test_queries_output.txt](../screenshots/phase4/test_queries_output.txt), and [queries/execution_plan.sql](../queries/execution_plan.sql) → [execution_plan_output.txt](../screenshots/phase4/execution_plan_output.txt).

## Phase V – functions, procedures, package, cursor, transactions

| Script | What it proves | Result (screenshots/phase5/) |
|---|---|---|
| [phase5/function2_valid_test.sql](phase5/function2_valid_test.sql) | `fn_calculate_expiry_date`: valid and invalid input | `03`–`05_function2_*.png` |
| [phase5/function3_valid_test.sql](phase5/function3_valid_test.sql) | `fn_is_donor_eligible`: valid, NULL and unknown donor | `06`–`09_function3_*.png` |
| [phase5/function4_test.sql](phase5/function4_test.sql) | `fn_donor_return_score`: donated, not donated, NULL, unknown | `10`–`14_function4_*.png` |
| [phase5/procedure2_testsql.sql](phase5/procedure2_testsql.sql) | `pr_mark_expired_units`, issued units untouched, rolled back | `18`–`20_procedure2_*.png` |
| [phase5/package_test.sql](phase5/package_test.sql) | `pkg_blood_unit_management` rejects negative and NULL warning periods | no separate screenshot |
| [phase5/cursor_test.sql](phase5/cursor_test.sql) | Explicit cursor with BULK COLLECT | `22_explicit_cursor_bulk_collect_test.png` |
| [phase5/transaction_management_test.sql](phase5/transaction_management_test.sql) | COMMIT, SAVEPOINT and ROLLBACK | `28_transaction_management_test.png` |

**Other Phase V screenshots:**
- Function 1 (`fn_available_stock`): `01_function1_compilation.png`, `02_function1_test.png`
- Procedure 1 (`pr_generate_expiry_alerts`): `15`–`17_procedure1_*.png`
- Procedure 3 (`pr_update_recall_outcome`): `21_procedure3_valid_update_test.png`
- Analyses: `23`–`27_analytics_*.png`

Details: [phase5/README.md](phase5/README.md).

## Phase VI – weekday/holiday rule, audit, security

| Script | What it proves | Result |
|---|---|---|
| [phase6/phase6_rule_tests.sql](phase6/phase6_rule_tests.sql) | Weekday INSERT/UPDATE/DELETE denied, weekend INSERT allowed, holiday INSERT denied, compound trigger, every attempt audited | [07_rule_tests_output.txt](../screenshots/phase6/07_rule_tests_output.txt), `phase6_01`–`phase6_04_*.png` |
| [phase6/phase6_security_tests.sql](phase6/phase6_security_tests.sql) | User without privileges blocked; SQL injection fails | [08_security_tests_output.txt](../screenshots/phase6/08_security_tests_output.txt), `phase6_05`–`phase6_07_*.png` |

Trace: [trace/](../trace/) (TKPROF for both transactions). Audit reports: [queries/phase6_audit_queries.sql](../queries/phase6_audit_queries.sql) → [10_audit_queries_output.txt](../screenshots/phase6/10_audit_queries_output.txt).

## Phase VII – innovation

| Script | What it proves | Result |
|---|---|---|
| [innovation/03_live_demo.sql](../innovation/03_live_demo.sql) | Donation recorded, 56-day rule, nightly job runs, alert raised, recall list built | [03_live_demo_output.txt](../screenshots/phase7/03_live_demo_output.txt), [innovation/screenshots/](../innovation/screenshots/) |
