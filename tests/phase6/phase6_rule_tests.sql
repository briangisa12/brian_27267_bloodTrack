-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : phase6_rule_tests.sql - weekday / weekend / holiday tests,
--             compound trigger, audit log
-- Run as    : start as brian_admin, from the repo root (the script switches
--             users with CONNECT)
-- =====================================================================
-- The rule depends on the date, so the owner sets TEST_CLOCK to a chosen day
-- and the employee BRIAN_CLERK then tries the change. The clock is cleared at
-- the end. Test changes are rolled back; audit rows stay (autonomous commit).

SET ECHO ON
SET VERIFY OFF
SET LINESIZE 200
SET PAGESIZE 100
COLUMN message FORMAT A110 WORD_WRAPPED
COLUMN performed_by FORMAT A14
COLUMN table_name FORMAT A14
COLUMN record_id FORMAT A24
SPOOL screenshots/phase6/07_rule_tests_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS DY') AS real_time FROM dual;

COLUMN start_id NEW_VALUE start_id
SELECT NVL(MAX(audit_id), 0) AS start_id FROM audit_log;

PROMPT ======================================================================
PROMPT TEST 1  Weekday (Tuesday 2026-12-08): INSERT, UPDATE and DELETE are DENIED
PROMPT ======================================================================
EXEC pr_set_test_date(DATE '2026-12-08');
CONNECT brian_clerk/&&clerk_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
ALTER SESSION SET CURRENT_SCHEMA = brian_admin;
SELECT USER AS session_user, fn_restricted_day AS rule_today FROM dual;
INSERT INTO donors (status) VALUES ('ACTIVE');
UPDATE donors SET deferral_reason = 'test' WHERE donor_id = 1;
DELETE FROM expiry_alerts WHERE alert_id = 1;
UPDATE blood_units SET status = 'DISCARDED' WHERE unit_id = 1;
ROLLBACK;

PROMPT ======================================================================
PROMPT TEST 2  Weekend (Saturday 2026-12-12): INSERT is ALLOWED
PROMPT ======================================================================
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
EXEC pr_set_test_date(DATE '2026-12-12');
CONNECT brian_clerk/&&clerk_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
ALTER SESSION SET CURRENT_SCHEMA = brian_admin;
SELECT USER AS session_user, NVL(fn_restricted_day, 'ALLOWED') AS rule_today FROM dual;
INSERT INTO donors (status) VALUES ('ACTIVE');
SELECT donor_id, status FROM donors WHERE source_row_no IS NULL;
UPDATE donor_recalls SET contacted_on = DATE '2026-12-12' WHERE recall_id = 1;
ROLLBACK;

PROMPT ======================================================================
PROMPT TEST 3  Compound trigger on a weekend: multi-row UPDATE allowed and
PROMPT         logged ONCE with the row count; issuing an EXPIRED unit is blocked
PROMPT ======================================================================
UPDATE blood_units SET status = 'DISCARDED'
WHERE  unit_id IN (SELECT unit_id FROM blood_units WHERE status = 'AVAILABLE' AND component_code = 'FFP'
                   ORDER BY unit_id FETCH FIRST 3 ROWS ONLY);
ROLLBACK;
UPDATE blood_units SET status = 'ISSUED'
WHERE  unit_id = (SELECT MIN(unit_id) FROM blood_units WHERE status = 'AVAILABLE');
ROLLBACK;

PROMPT ======================================================================
PROMPT TEST 4  Public holiday on a weekend (Saturday 2026-12-26, Boxing Day): INSERT is DENIED
PROMPT ======================================================================
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
EXEC pr_set_test_date(DATE '2026-12-26');
SELECT * FROM vw_upcoming_holidays;
CONNECT brian_clerk/&&clerk_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
ALTER SESSION SET CURRENT_SCHEMA = brian_admin;
SELECT USER AS session_user, fn_restricted_day AS rule_today FROM dual;
INSERT INTO donors (status) VALUES ('ACTIVE');
ROLLBACK;

PROMPT ======================================================================
PROMPT TEST 5  The rule also applies through Phase V procedures (weekday)
PROMPT ======================================================================
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
EXEC pr_set_test_date(DATE '2026-12-08');
CONNECT brian_clerk/&&clerk_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
EXEC brian_admin.pr_update_recall_outcome(1, 'DECLINED');
ROLLBACK;

PROMPT ======================================================================
PROMPT TEST 6  Schema owner (system jobs, maintenance) on a weekday: allowed and logged
PROMPT ======================================================================
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
UPDATE donors SET deferral_reason = deferral_reason WHERE donor_id = 1;
ROLLBACK;

PROMPT ======================================================================
PROMPT Back to the real date
PROMPT ======================================================================
EXEC pr_set_test_date(NULL);
SELECT TO_CHAR(fn_effective_date, 'YYYY-MM-DD DY') AS effective_date,
       NVL(fn_restricted_day, 'ALLOWED') AS rule_today FROM dual;

PROMPT ======================================================================
PROMPT AUDIT LOG: every attempt above, allowed or denied, with the user name
PROMPT ======================================================================
SELECT audit_id, performed_by, table_name, operation, outcome, record_id,
       TO_CHAR(performed_at, 'YYYY-MM-DD HH24:MI:SS') AS performed_at, message
FROM   audit_log
WHERE  audit_id > &start_id
ORDER  BY audit_id;

SPOOL OFF
