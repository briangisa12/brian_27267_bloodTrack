# Phase V – PL/SQL Development
## Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

**Student Name:** Brian Ganza GISAGARA  
**Student ID:** 27267  
**Group:** Wednesday Group C  
**Database User:** BRIAN_ADMIN  
**PDB:** WED_27267_BRIAN_BLOODTRACK_DB  
**Project:** Blood Donor Recall and Unit Expiry Tracker

---

## 1. Business Problems Solved by Procedures and Functions

### Procedures

1. **PR_GENERATE_EXPIRY_ALERTS:** Identifies available blood units approaching or past their expiry dates and creates corresponding records in EXPIRY_ALERTS. Duplicate alerts are prevented.

2. **PR_MARK_EXPIRED_UNITS:** Updates available blood units whose expiry dates have passed to the EXPIRED status. This helps maintain accurate inventory records.

3. **PR_UPDATE_RECALL_OUTCOME:** Updates the outcome of a donor recall and records the contact date. This allows the blood bank to track donor responses to recall campaigns.

These procedures centralize business operations in the database and help maintain consistent data.

### Functions

1. **FN_AVAILABLE_STOCK:** Calculates the number of available, unexpired blood units for a specified component.

2. **FN_CALCULATE_EXPIRY_DATE:** Calculates the expiry date of a blood component using its donation date and shelf life retrieved from COMPONENT_TYPES.

3. **FN_IS_DONOR_ELIGIBLE:** Checks whether a donor's current status allows them to donate. It validates the donor ID and handles missing donors and invalid inputs.

4. **FN_DONOR_RETURN_SCORE:** Calculates a recall outcome score. A DONATED outcome receives 100, while other recall outcomes receive 0.

These functions provide reusable business logic and reduce the need to repeat calculations and validation in application code.

---

## 2. Handling Future Changes to Column Data Types and Sizes

I use Oracle's `%TYPE` and `%ROWTYPE` attributes when declaring PL/SQL variables and parameters.

Examples include:

- `DONORS.DONOR_ID%TYPE` for donor identifiers.
- `DONATIONS.DONATION_DATE%TYPE` for donation dates.
- `COMPONENT_TYPES.COMPONENT_CODE%TYPE` for component codes.
- `BLOOD_UNITS%ROWTYPE` to represent a complete blood unit record where required.

These attributes reduce dependency on manually declared data types. When the underlying column definitions change, dependent PL/SQL declarations can adapt when the relevant objects are recompiled.

---

## 3. Handling Values That May Change in the Future

Values that may change should be retrieved from database tables or centralized definitions rather than unnecessarily hard-coded.

Examples:

- Blood component shelf life is retrieved from `COMPONENT_TYPES.SHELF_LIFE_DAYS`.
- Blood unit statuses follow the values permitted by the existing database constraints.
- Expiry alert periods are supplied through the `P_DAYS_AHEAD` parameter.
- Recall outcomes follow the values allowed by the existing DONOR_RECALLS constraint.

This approach makes future policy changes easier and reduces duplicated business rules.

---

## 4. Exception Handling

Exception handling is included in the implemented procedures and functions to manage invalid input, missing records and unexpected database errors.

Oracle exceptions and error-handling techniques include:

- `NO_DATA_FOUND`: Handles situations where a requested record cannot be found.
- `TOO_MANY_ROWS`: Handles queries that unexpectedly return multiple records.
- `DUP_VAL_ON_INDEX`: Handles duplicate records that violate unique constraints.
- `VALUE_ERROR`: Handles invalid values or conversion errors.
- `WHEN OTHERS`: Handles unexpected errors.

User-defined errors are raised using `RAISE_APPLICATION_ERROR` with meaningful error codes and messages.

Examples from the implementation include:

- ORA-20002: Invalid component code.
- ORA-20007: Donor ID is required.
- ORA-20008: Donor does not exist.
- ORA-20013: Invalid expiry alert period.
- ORA-20016: Recall ID is required.
- ORA-20017: Recall record does not exist.
- ORA-20018: Invalid recall outcome.

The tests include valid inputs, invalid inputs, missing records and edge cases.

---

## 5. Transaction Management

Transaction management ensures that database changes can be committed or rolled back safely.

The implementation demonstrates:

- **COMMIT:** Permanently saves a transaction's changes.
- **ROLLBACK:** Reverses uncommitted changes.
- **SAVEPOINT:** Creates a point within a transaction to which partial changes can be rolled back.

The implemented procedures do not automatically commit their changes. This allows the calling application or database user to control the transaction.

The transaction test uses a donor recall record to demonstrate partial rollback, complete rollback and successful commit. The original test record is restored after the demonstration.

---

## 6. Business Meaning of Window Functions

Five analytical SQL queries use window functions to answer business questions.

1. **ROW_NUMBER – Donor Donation Ranking:** Which donors have made the highest number of blood donations? Donors are ranked by donation frequency.

2. **RANK – Donation Site Volume Ranking:** Which donation sites have collected the greatest total blood volume?

3. **SUM OVER – Monthly Cumulative Donation Volume:** How does the cumulative volume of blood collected grow over time?

4. **LAG – Monthly Donation Comparison:** How does each month's donation volume compare with the previous available month?

5. **DENSE_RANK – Component Expiry Ranking:** Which blood components have the greatest number of expired units?

These analytical queries help management understand donor activity, monitor collection performance and identify inventory expiry patterns.

---

## 7. Proving That Database Objects Compile Successfully

Oracle SQL Developer is used to compile and verify the implemented procedures, functions and package objects.

The following query checks the object compilation status:

```sql
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
ORDER BY object_type, object_name;
```

The following query identifies compilation errors:

```sql
SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, sequence;
```

All implemented Phase V objects should have a `VALID` status, and the compilation error query should return no errors for those objects.

Screenshots of successful compilation and test execution are saved in the `screenshots/phase5/` folder.

---

## 8. Naming Conventions

Consistent naming conventions make database code easier to understand, maintain and debug.

| Database object | Naming convention | Example |
|---|---|---|
| Procedures | PR_ | PR_GENERATE_EXPIRY_ALERTS |
| Functions | FN_ | FN_AVAILABLE_STOCK |
| Packages | PKG_ | PKG_BLOOD_UNIT_MANAGEMENT |
| Cursors | C_ | C_AVAILABLE_UNITS |
| Exceptions | EX_ | EX_DONOR_NOT_ELIGIBLE |
| IN parameters | P_ | P_DONOR_ID |
| OUT parameters | P_OUT_ | P_OUT_UNIT_ID |
| IN OUT parameters | P_IO_ | P_IO_TOTAL |
| Local variables | V_ | V_TOTAL_UNITS |
| Constants | C_ | C_MIN_DONATION_GAP |

These conventions distinguish database objects, parameters, variables and exceptions.

---

## 9. Package Development

The project includes the package `PKG_BLOOD_UNIT_MANAGEMENT`.

It groups the following related operations:

- `GENERATE_EXPIRY_ALERTS`
- `MARK_EXPIRED_UNITS`

The package body also contains a private function named `IS_VALID_WARNING_PERIOD`, which validates the expiry warning period before the public alert-generation procedure is executed.

The package helps organize related blood-unit management operations and supports code reuse.

---

## 10. Explicit Cursor and BULK COLLECT

The project includes `PR_LIST_AVAILABLE_UNITS_BULK`.

This procedure uses an explicit cursor to retrieve available blood unit IDs and `BULK COLLECT` to fetch records in batches of 100.

The test retrieved 941 available blood units in nine full batches of 100 and a final batch of 41.

This demonstrates how bulk processing can reduce repeated row-by-row fetching and improve efficiency when handling larger datasets.

---

## 11. Testing and Evidence

Testing covers normal operations, invalid inputs, missing records, duplicate prevention, transaction recovery and analytical query execution.

The following evidence is maintained in the project:

- Function compilation and execution screenshots.
- Procedure compilation and execution screenshots.
- Package compilation and execution screenshots.
- Explicit cursor and BULK COLLECT execution screenshot.
- Transaction management screenshot.
- Five analytical SQL query scripts and their results.
- Test documentation in `tests/phase5/README.md`.

The tests verify expected behavior and confirm that temporary database changes can be rolled back where appropriate.

---

## Conclusion

Phase V extends the BloodTrack database using Oracle PL/SQL procedures, functions, a package, explicit cursor processing, bulk collection and analytical window functions.

The implementation focuses on blood unit expiry monitoring, recall outcome management, donor-related calculations and inventory analysis.

The completed work was developed using the existing Phase IV database structure without recreating the existing tables. Testing and screenshots provide evidence of compilation, execution, exception handling and transaction management.