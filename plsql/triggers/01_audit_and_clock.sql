-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 01_audit_and_clock.sql - audit logging procedure, test clock,
--             upcoming-holidays view
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- HOLIDAYS and AUDIT_LOG were created in Phase IV (database/ddl/01_create_tables.sql):
--   AUDIT_LOG(audit_id, table_name, operation, record_id, performed_by,
--             performed_at, outcome ALLOWED/DENIED, message)
-- This script adds what the Phase VI rule needs on top of them.

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase6/01_audit_and_clock_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- ---------------------------------------------------------------------
-- TEST_CLOCK: lets the owner simulate a date (weekend, holiday) so the
-- rule can be tested on a normal weekday. One row at most. Only the owner
-- can change it: no grants are given on this table.
-- ---------------------------------------------------------------------
BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name = 'TEST_CLOCK') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE test_clock PURGE';
  END LOOP;
END;
/
CREATE TABLE test_clock (
  clock_id       NUMBER(1) CONSTRAINT nn_test_clock_clock_id NOT NULL,
  simulated_date DATE      CONSTRAINT nn_test_clock_simulated_date NOT NULL,
  set_by         VARCHAR2(128) DEFAULT USER CONSTRAINT nn_test_clock_set_by NOT NULL,
  CONSTRAINT pk_test_clock PRIMARY KEY (clock_id) USING INDEX TABLESPACE bloodtrack_idx,
  CONSTRAINT ck_test_clock_clock_id CHECK (clock_id = 1)
) TABLESPACE bloodtrack_data;

-- Simulate a date (owner only) / go back to the real date
CREATE OR REPLACE PROCEDURE pr_set_test_date (p_date IN DATE) IS
BEGIN
  DELETE FROM test_clock;
  IF p_date IS NOT NULL THEN
    INSERT INTO test_clock (clock_id, simulated_date) VALUES (1, p_date);
  END IF;
  COMMIT;
END pr_set_test_date;
/

-- The date the rule uses: the simulated date if one is set, otherwise SYSDATE
CREATE OR REPLACE FUNCTION fn_effective_date RETURN DATE IS
  v_date DATE;
BEGIN
  SELECT MAX(simulated_date) INTO v_date FROM test_clock;
  RETURN NVL(v_date, SYSDATE);
END fn_effective_date;
/

-- ---------------------------------------------------------------------
-- PR_LOG_AUDIT: writes one AUDIT_LOG row in an AUTONOMOUS TRANSACTION.
-- It commits on its own, so the row survives even when the trigger that
-- called it raises an error and the user's change is rolled back.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE pr_log_audit (
  p_table     IN VARCHAR2,
  p_operation IN VARCHAR2,
  p_outcome   IN VARCHAR2,
  p_message   IN VARCHAR2,
  p_record_id IN VARCHAR2 DEFAULT NULL
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (table_name, operation, record_id, performed_by, performed_at, outcome, message)
  VALUES (UPPER(p_table), UPPER(p_operation), SUBSTR(p_record_id, 1, 40),
          SYS_CONTEXT('USERENV', 'SESSION_USER'),          -- the person logged in, not the code owner
          SYSTIMESTAMP, p_outcome,
          SUBSTR(p_message || ' [host=' || SYS_CONTEXT('USERENV','HOST')
                 || ', os_user=' || SYS_CONTEXT('USERENV','OS_USER') || ']', 1, 4000));
  COMMIT;
END pr_log_audit;
/

-- Holidays of the upcoming month: from the effective date up to the same
-- day next month (ADD_MONTHS handles month and year ends)
CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT holiday_date, holiday_name,
       TO_CHAR(holiday_date, 'DAY', 'NLS_DATE_LANGUAGE=ENGLISH') AS day_name
FROM   holidays
WHERE  holiday_date >= TRUNC(fn_effective_date)
AND    holiday_date <  ADD_MONTHS(TRUNC(fn_effective_date), 1);

SELECT object_name, object_type, status FROM user_objects
WHERE  object_name IN ('TEST_CLOCK','PR_SET_TEST_DATE','FN_EFFECTIVE_DATE','PR_LOG_AUDIT','VW_UPCOMING_HOLIDAYS')
ORDER  BY object_type, object_name;

SPOOL OFF
