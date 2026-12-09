# BloodTrack – Phase V Testing Documentation

## Project Information

- **Student Name:** Brian Ganza GISAGARA
- **Student ID:** 27267
- **Group:** Wednesday Group C
- **Project:** Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
- **Database:** Oracle Database
- **Schema:** BRIAN_ADMIN

## 1. Introduction

This document records the testing activities performed during Phase V PL/SQL development of the BloodTrack system.

Testing covers:

- PL/SQL functions
- Standalone procedures
- Package procedures and private helper function
- Explicit cursor and BULK COLLECT
- Analytical queries using SQL window functions
- Transaction management using COMMIT, SAVEPOINT, and ROLLBACK
- Normal, edge-case, and invalid-input scenarios

Tests were executed using Oracle SQL Developer. Database changes made during temporary tests were rolled back where appropriate to preserve the existing database records.

## 2. Function Testing

### 2.1 FN_AVAILABLE_STOCK

**Purpose:** Counts available and unexpired blood units for a specified blood component.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Valid component code RBC | Return available stock count | Returned 0 | PASS |
| Invalid component code XYZ | Raise ORA-20002 | ORA-20002 raised | PASS |

### 2.2 FN_CALCULATE_EXPIRY_DATE

**Purpose:** Calculates the expiry date of a blood component using its donation date and component shelf life.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Donation date 01-JAN-2026, component RBC | Return calculated expiry date | 12-FEB-2026 | PASS |
| Invalid component XYZ | Raise ORA-20005 | ORA-20005 raised | PASS |

### 2.3 FN_IS_DONOR_ELIGIBLE

**Purpose:** Checks whether a donor has an ACTIVE status.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Existing active donor ID 1 | Return ELIGIBLE | ELIGIBLE | PASS |
| NULL donor ID | Raise ORA-20007 | ORA-20007 raised | PASS |
| Non-existing donor ID -1 | Raise ORA-20008 | ORA-20008 raised | PASS |

**Testing limitation:** The existing database constraint on donor deferral dates prevents a DEFERRED donor record from being stored. All 748 existing donor records have ACTIVE status. The NOT ELIGIBLE branch is implemented, but could not be demonstrated using an existing deferred donor without changing the original database constraints or data.

### 2.4 FN_DONOR_RETURN_SCORE

**Purpose:** Calculates a recall outcome score based on the recorded donor recall outcome.

Scoring rule:
- DONATED = 100
- Other recorded outcomes = 0

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Recall ID 52, outcome DONATED | Return 100 | 100 | PASS |
| Recall ID 69, outcome NOT_DONATED | Return 0 | 0 | PASS |
| NULL recall ID | Raise ORA-20010 | ORA-20010 raised | PASS |
| Non-existing recall ID -1 | Raise ORA-20011 | ORA-20011 raised | PASS |

## 3. Standalone Procedure Testing

### 3.1 PR_GENERATE_EXPIRY_ALERTS

**Purpose:** Generates expiry alerts for AVAILABLE blood units whose expiry dates fall within the specified warning period, including already expired units. It prevents duplicate alerts for the same unit and alert date.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Generate alerts using a valid warning period | Create missing alerts | 933 alerts created | PASS |
| Execute again using the same period | Avoid duplicate alerts | 0 new alerts created | PASS |
| Negative warning period | Raise ORA-20013 | ORA-20013 raised | PASS |
| NULL warning period | Raise ORA-20013 | ORA-20013 raised | PASS |
| Rollback test | Restore original alert count | Restored from 961 to 28 | PASS |

The procedure does not commit transactions internally. This allows the caller to control COMMIT and ROLLBACK.

### 3.2 PR_MARK_EXPIRED_UNITS

**Purpose:** Updates AVAILABLE blood units whose expiry dates are earlier than the current date to EXPIRED.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Execute procedure | Update expired available units | 941 units updated | PASS |
| Execute again | No additional units updated | 0 units updated | PASS |
| Verify issued units | Issued units remain unchanged | 6 issued units remained unchanged | PASS |
| Rollback test | Restore original statuses | 941 AVAILABLE and 6 ISSUED | PASS |

### 3.3 PR_UPDATE_RECALL_OUTCOME

**Purpose:** Updates a donor recall outcome and records the contact date.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Update recall ID 52 to NO_ANSWER | Update outcome and contact date | Updated successfully | PASS |
| Invalid outcome | Raise ORA-20018 | ORA-20018 raised | PASS |
| NULL recall ID | Raise ORA-20016 | ORA-20016 raised | PASS |
| Non-existing recall ID 749 | Raise ORA-20017 | ORA-20017 raised | PASS |
| Rollback test | Restore original record | DONATED and CONTACTED_ON NULL | PASS |

## 4. Package Testing

**Package:** PKG_BLOOD_UNIT_MANAGEMENT

The package groups the blood-unit expiry management procedures and contains a private helper function named `is_valid_warning_period`.

Both the package specification and package body compiled successfully with VALID status.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Generate expiry alerts using 30 days | Generate missing alerts | 933 alerts created | PASS |
| Negative warning period | Reject invalid input | ORA-20013 raised | PASS |
| NULL warning period | Reject invalid input | ORA-20013 raised | PASS |
| Mark expired units | Update expired available units | 941 units updated | PASS |
| Rollback package tests | Restore original database state | 941 AVAILABLE and 6 ISSUED | PASS |

The private helper function validates the warning period before the package generates expiry alerts.

## 5. Explicit Cursor and BULK COLLECT Testing

**Procedure:** PR_LIST_AVAILABLE_UNITS_BULK

**Purpose:** Uses an explicit cursor and BULK COLLECT to retrieve available blood unit IDs in batches of 100.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Retrieve available units | Retrieve all available units in batches | 941 units retrieved | PASS |
| Batch processing | Retrieve batches of up to 100 | Nine batches of 100 and one batch of 41 | PASS |
| Final total | Display total retrieved units | 941 | PASS |

This test demonstrates explicit cursor processing and BULK COLLECT with a LIMIT of 100.

## 6. Analytical Query Testing

Five analytical SQL queries were developed using window functions to answer business questions about donors, donation sites, donation trends, and blood component inventory.

### Query 1: Donor Donation Ranking

**File:** `01_donor_donation_ranking.sql`

**Business question:** Which donors have made the highest number of blood donations?

- Used `ROW_NUMBER()` to rank donors.
- Returned 748 donor records.
- Donor ID 1 ranked first with 50 donations.

**Result:** PASS

### Query 2: Site Donation Volume Ranking

**File:** `02_site_donation_volume_ranking.sql`

**Business question:** Which donation sites have collected the greatest total blood volume?

- Used `RANK()` to rank donation sites by total collected volume.
- The available donation data returned one represented site.
- Site ID 1 recorded 1,031,250 cc.

**Result:** PASS

### Query 3: Monthly Cumulative Donation Volume

**File:** `03_monthly_cumulative_donation_volume.sql`

**Business question:** How much blood is collected each month, and how does the cumulative total grow over time?

- Used `SUM() OVER()` to calculate cumulative donation volume.
- Returned 98 monthly records.
- Covered January 1999 through March 2007.
- Final cumulative volume was 1,031,250 cc.

**Result:** PASS

### Query 4: Monthly Donation Comparison

**File:** `04_monthly_donation_comparison.sql`

**Business question:** How does each month's donation volume compare with the previous available month?

- Used `LAG()` to retrieve the previous available month's donation volume.
- Returned 98 monthly records.
- The first month has no previous month and therefore returns NULL for the previous-month value.

**Result:** PASS

### Query 5: Component Expiry Ranking

**File:** `05_component_stock_ranking.sql`

**Business question:** Which blood components have the greatest number of expired blood units?

- Used `DENSE_RANK()` to rank components by expired unit count.
- Identified 941 expired units among the AVAILABLE units.
- Results:

| Component | Expired units | Rank |
|---|---:|---:|
| FFP | 928 | 1 |
| RBC | 8 | 2 |
| PLT | 5 | 3 |
| **Total** | **941** | |

**Result:** PASS

**Note:** The original available-stock question returned no unexpired available units because all 941 AVAILABLE units were already expired. The analytical question was therefore adjusted to examine expired inventory without modifying existing database records.

## 7. Transaction Management Testing

**File:** `transaction_management_test.sql`

**Purpose:** Demonstrates transaction control using COMMIT, SAVEPOINT, ROLLBACK TO SAVEPOINT, and ROLLBACK.

Recall ID 52 was used as the test record.

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| First update to NO_ANSWER | Update record | Updated successfully | PASS |
| Create SAVEPOINT | Establish savepoint | Savepoint created | PASS |
| Second update to DECLINED | Temporarily change outcome | Updated successfully | PASS |
| ROLLBACK TO SAVEPOINT | Restore NO_ANSWER | NO_ANSWER restored | PASS |
| Full ROLLBACK | Restore original DONATED outcome | DONATED restored | PASS |
| COMMIT test | Permanently save NO_ANSWER | Commit successful | PASS |
| Restore original test record | Restore DONATED and NULL contact date | Restored and committed | PASS |

**Final verification:** Recall ID 52 was restored to `DONATED`, with `CONTACTED_ON` set to NULL.

## 8. Screenshots and Supporting Test Files

Screenshots are stored in [screenshots/phase5/](../../screenshots/phase5/).

### Function test screenshots

- [`01_function1_compilation.png`](../../screenshots/phase5/01_function1_compilation.png)
- [`02_function1_test.png`](../../screenshots/phase5/02_function1_test.png)
- [`03_function2_compilation.png`](../../screenshots/phase5/03_function2_compilation.png)
- [`04_function2_valid_test.png`](../../screenshots/phase5/04_function2_valid_test.png)
- [`05_function2_invalid_test.png`](../../screenshots/phase5/05_function2_invalid_test.png)
- [`06_function3_compilation.png`](../../screenshots/phase5/06_function3_compilation.png)
- [`07_function3_valid_test.png`](../../screenshots/phase5/07_function3_valid_test.png)
- [`08_function3_null_test.png`](../../screenshots/phase5/08_function3_null_test.png)
- [`09_function3_invalid_id_test.png`](../../screenshots/phase5/09_function3_invalid_id_test.png)
- [`10_function4_compilation.png`](../../screenshots/phase5/10_function4_compilation.png)
- [`11_function4_donated_test.png`](../../screenshots/phase5/11_function4_donated_test.png)
- [`12_function4_not_donated_test.png`](../../screenshots/phase5/12_function4_not_donated_test.png)
- [`13_function4_null_test.png`](../../screenshots/phase5/13_function4_null_test.png)
- [`14_function4_invalid_id_test.png`](../../screenshots/phase5/14_function4_invalid_id_test.png)

### Procedure test screenshots

- [`15_procedure1_compilation.png`](../../screenshots/phase5/15_procedure1_compilation.png)
- [`16_procedure1_successful_test.png`](../../screenshots/phase5/16_procedure1_successful_test.png)
- [`17_procedure1_invalid_input_test.png`](../../screenshots/phase5/17_procedure1_invalid_input_test.png)
- [`18_procedure2_successful_test.png`](../../screenshots/phase5/18_procedure2_successful_test.png)
- [`19_procedure2_issued_units_test.png`](../../screenshots/phase5/19_procedure2_issued_units_test.png)
- [`20_procedure2_final_verification.png`](../../screenshots/phase5/20_procedure2_final_verification.png)
- [`21_procedure3_valid_update_test.png`](../../screenshots/phase5/21_procedure3_valid_update_test.png)

### Cursor and transaction screenshots

- [`22_explicit_cursor_bulk_collect_test.png`](../../screenshots/phase5/22_explicit_cursor_bulk_collect_test.png)
- [`28_transaction_management_test.png`](../../screenshots/phase5/28_transaction_management_test.png)

### Analytical query screenshots

- [`23_analytics_query1_donor_ranking.png`](../../screenshots/phase5/23_analytics_query1_donor_ranking.png)
- [`24_analytics_query2_site_ranking.png`](../../screenshots/phase5/24_analytics_query2_site_ranking.png)
- [`25_analytics_query3_monthly_cumulative.png`](../../screenshots/phase5/25_analytics_query3_monthly_cumulative.png)
- [`26_analytics_query4_monthly_comparison.png`](../../screenshots/phase5/26_analytics_query4_monthly_comparison.png)
- [`27_analytics_query5_component_expiry_ranking.png`](../../screenshots/phase5/27_analytics_query5_component_expiry_ranking.png)

### Supporting test scripts

- `transaction_management_test.sql`
- `procedure2_testsql.sql`
- Individual function and procedure test scripts, where applicable.

## 9. Overall Testing Conclusion

Phase V testing successfully demonstrated the implementation and execution of the developed PL/SQL functions, standalone procedures, package, explicit cursor with BULK COLLECT, analytical window-function queries, and transaction management operations.

Normal, edge-case, and invalid-input tests were performed for the implemented functions and procedures. Expected application errors were raised for invalid inputs. Temporary database changes were rolled back where appropriate, and the original test records and unit statuses were verified.

The analytical queries produced useful insights into donor participation, donation-site volume, monthly donation trends, and expired blood inventory.

The testing results demonstrate that the Phase V PL/SQL components execute successfully against the existing BloodTrack database schema.