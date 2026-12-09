-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : phase6_security_tests.sql - privileges and SQL injection
-- Run as    : start as brian_admin, from the repo root (switches users)
-- =====================================================================

SET ECHO ON
SET VERIFY OFF
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON
SPOOL screenshots/phase6/08_security_tests_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

PROMPT ======================================================================
PROMPT TEST 7  A user without the required privileges is blocked
PROMPT ======================================================================
CONNECT brian_auditor/&&auditor_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
SELECT USER AS session_user, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
PROMPT Auditor can read the reports:
SELECT component_code, status, units FROM brian_admin.vw_stock_summary ORDER BY 1, 2;
PROMPT Auditor tries to change data (expect ORA-41900 / ORA-01031 / ORA-00942):
INSERT INTO brian_admin.donors (status) VALUES ('ACTIVE');
UPDATE brian_admin.vw_recall_report SET outcome = 'DECLINED' WHERE donor_id = 1;
DELETE FROM brian_admin.audit_log;

CONNECT brian_clerk/&&clerk_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
SELECT USER AS session_user FROM dual;
PROMPT Employee tries to erase the audit trail, add a holiday, or move the test clock (expect errors):
DELETE FROM brian_admin.audit_log;
INSERT INTO brian_admin.holidays VALUES (DATE '2026-12-14', 'Fake day off');
EXEC brian_admin.pr_set_test_date(DATE '2026-12-12');

PROMPT ======================================================================
PROMPT TEST 8  SQL injection
PROMPT ======================================================================
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
PROMPT 8a. What an UNSAFE version (string concatenation) would run - built for the demo only, then dropped:
CREATE OR REPLACE FUNCTION fn_search_audit_unsafe (p_user IN VARCHAR2) RETURN NUMBER IS
  v_count NUMBER;
  v_sql   VARCHAR2(500) := 'SELECT COUNT(*) FROM audit_log WHERE performed_by = ''' || p_user || '''';
BEGIN
  DBMS_OUTPUT.PUT_LINE('SQL run: ' || v_sql);
  EXECUTE IMMEDIATE v_sql INTO v_count;
  RETURN v_count;
END;
/
SELECT fn_search_audit_unsafe('NOBODY') AS rows_for_normal_input FROM dual;
SELECT fn_search_audit_unsafe('NOBODY'' OR ''1''=''1') AS rows_for_injected_input FROM dual;
PROMPT ^ The injected input turned the filter into OR 1=1 and returned EVERY audit row.
DROP FUNCTION fn_search_audit_unsafe;

PROMPT 8b. The real function fn_search_audit (bind variables + DBMS_ASSERT), run by the auditor:
CONNECT brian_auditor/&&auditor_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
VARIABLE rc REFCURSOR
PROMPT Normal search for BRIAN_CLERK, denied attempts only:
EXEC :rc := brian_admin.fn_search_audit('BRIAN_CLERK', 'DENIED', 'PERFORMED_AT');
PRINT rc
PROMPT Same injection in the user name: treated as a plain value, returns no rows:
EXEC :rc := brian_admin.fn_search_audit('NOBODY'' OR ''1''=''1', NULL, 'PERFORMED_AT');
PRINT rc
PROMPT Injection through the sort column: rejected before any SQL runs (expect ORA-20110):
EXEC :rc := brian_admin.fn_search_audit('BRIAN_CLERK', NULL, 'audit_id; DROP TABLE donors');
PROMPT Table DONORS still exists:
SELECT COUNT(*) AS donors_rows FROM brian_admin.vw_donation_history WHERE ROWNUM = 1;

SPOOL OFF
