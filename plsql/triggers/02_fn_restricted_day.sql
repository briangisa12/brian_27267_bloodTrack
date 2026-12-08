-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 02_fn_restricted_day.sql - is a date a weekday or a holiday?
--             + pr_check_dml_rule, the single place the rule is enforced
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase6/02_fn_restricted_day_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- ---------------------------------------------------------------------
-- FN_RESTRICTED_DAY: returns why changes are forbidden on p_date, or NULL
-- when they are allowed.
--   * Monday-Friday              -> 'WEEKDAY (TUESDAY)'
--   * public holiday of the upcoming month (holiday table, from the checked
--     date up to the same day next month) -> 'PUBLIC HOLIDAY (Boxing Day)'
--     A holiday that falls on a weekend is still forbidden.
-- The day name is computed with NLS_DATE_LANGUAGE=ENGLISH so the result
-- does not depend on the session language.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_restricted_day (p_date IN DATE DEFAULT NULL) RETURN VARCHAR2 IS
  v_date    DATE := TRUNC(NVL(p_date, fn_effective_date));
  v_day     VARCHAR2(3) := TO_CHAR(v_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
  v_holiday holidays.holiday_name%TYPE;
BEGIN
  SELECT MAX(holiday_name) INTO v_holiday
  FROM   holidays
  WHERE  holiday_date = v_date
  AND    holiday_date >= v_date                      -- inside the upcoming-month window
  AND    holiday_date <  ADD_MONTHS(v_date, 1);
  IF v_holiday IS NOT NULL THEN
    RETURN 'PUBLIC HOLIDAY (' || v_holiday || ')';
  ELSIF v_day NOT IN ('SAT', 'SUN') THEN
    RETURN 'WEEKDAY (' || TRIM(TO_CHAR(v_date, 'DAY', 'NLS_DATE_LANGUAGE=ENGLISH')) || ')';
  END IF;
  RETURN NULL;
END fn_restricted_day;
/

-- ---------------------------------------------------------------------
-- PR_CHECK_DML_RULE: called by every protected-table trigger.
--   * The schema owner (system jobs, maintenance) is not an employee: always
--     allowed, but still logged.
--   * Employees: denied on weekdays and holidays with a clear message
--     (ORA-20100 weekday, ORA-20101 holiday); the DENIED row is logged first.
--   * p_log_allowed = FALSE lets the compound trigger write its own, more
--     detailed ALLOWED row after the statement.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_check_dml_rule (
  p_table       IN VARCHAR2,
  p_operation   IN VARCHAR2,
  p_log_allowed IN BOOLEAN DEFAULT TRUE
) IS
  v_user   VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
  v_reason VARCHAR2(200);
  v_date   DATE := fn_effective_date;
  v_msg    VARCHAR2(400);
BEGIN
  IF v_user = $$PLSQL_UNIT_OWNER THEN
    IF p_log_allowed THEN
      pr_log_audit(p_table, p_operation, 'ALLOWED', 'Schema owner (system/maintenance) is not restricted');
    END IF;
    RETURN;
  END IF;

  v_reason := fn_restricted_day(v_date);
  IF v_reason IS NOT NULL THEN
    v_msg := 'ACCESS DENIED: ' || p_operation || ' on ' || p_table || ' is not allowed on '
             || TO_CHAR(v_date, 'YYYY-MM-DD') || ', a ' || v_reason
             || '. Employees may change data only on weekends that are not public holidays.';
    pr_log_audit(p_table, p_operation, 'DENIED', v_msg);
    RAISE_APPLICATION_ERROR(CASE WHEN v_reason LIKE 'PUBLIC HOLIDAY%' THEN -20101 ELSE -20100 END, v_msg);
  END IF;

  IF p_log_allowed THEN
    pr_log_audit(p_table, p_operation, 'ALLOWED',
                 'Allowed on ' || TO_CHAR(v_date, 'YYYY-MM-DD DY', 'NLS_DATE_LANGUAGE=ENGLISH') || ' (weekend, not a holiday)');
  END IF;
END pr_check_dml_rule;
/

SHOW ERRORS

-- Quick check of the function on known dates: Tuesday, Saturday, Christmas (Friday),
-- Boxing Day (Saturday), New Year (Friday), Labour Day 2027 (Saturday)
COLUMN result FORMAT A32
SELECT TO_CHAR(d, 'YYYY-MM-DD') AS checked_date, TO_CHAR(d, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') AS day,
       NVL(fn_restricted_day(d), 'ALLOWED') AS result
FROM  (SELECT DATE '2026-12-08' d FROM dual UNION ALL
       SELECT DATE '2026-12-12'   FROM dual UNION ALL
       SELECT DATE '2026-12-25'   FROM dual UNION ALL
       SELECT DATE '2026-12-26'   FROM dual UNION ALL
       SELECT DATE '2027-01-01'   FROM dual UNION ALL
       SELECT DATE '2027-05-01'   FROM dual);

SPOOL OFF
