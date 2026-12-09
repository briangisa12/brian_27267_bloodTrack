-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : trace_transactions.sql - SQL Trace of two transactions + TKPROF
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Both transactions record the same business change: 50 recall outcomes
-- set to DECLINED after a call round.
--   T1 row-by-row : the Phase V procedure pr_update_recall_outcome called 50
--                   times (what the recall screen does, one donor at a time)
--   T2 set-based  : one UPDATE statement for the same 50 rows
-- Each runs in its own session with its own trace file, then is rolled
-- back so the data does not change. Triggers fire in both, so the audit
-- cost is part of the comparison. TKPROF output goes to trace/.

SET ECHO ON
SET VERIFY OFF
SET LINESIZE 200
SET SERVEROUTPUT ON
SPOOL screenshots/phase6/09_trace_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;
COLUMN trc NEW_VALUE trc FORMAT A90

PROMPT ===== T1: row-by-row, 50 procedure calls
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
ALTER SESSION SET tracefile_identifier = 'T1_ROW_BY_ROW';
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET sql_trace = TRUE;
BEGIN
  FOR r IN (SELECT recall_id FROM donor_recalls WHERE recall_id <= 50 ORDER BY recall_id) LOOP
    pr_update_recall_outcome(r.recall_id, 'DECLINED');
  END LOOP;
END;
/
ROLLBACK;
ALTER SESSION SET sql_trace = FALSE;
SELECT value AS trc FROM v$diag_info WHERE name = 'Default Trace File';
HOST tkprof &trc trace/t1_row_by_row_tkprof.txt sys=no sort=exeela,fchela

PROMPT ===== T2: set-based, one UPDATE for the same 50 rows
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db
ALTER SESSION SET tracefile_identifier = 'T2_SET_BASED';
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET sql_trace = TRUE;
UPDATE donor_recalls
SET    outcome = 'DECLINED', contacted_on = TRUNC(SYSDATE)
WHERE  recall_id <= 50;
ROLLBACK;
ALTER SESSION SET sql_trace = FALSE;
SELECT value AS trc FROM v$diag_info WHERE name = 'Default Trace File';
HOST tkprof &trc trace/t2_set_based_tkprof.txt sys=no sort=exeela,fchela

PROMPT ===== Audit rows written by the two transactions (T1 = 50, T2 = 1)
SELECT performed_by, table_name, operation, outcome, COUNT(*) AS attempts
FROM   audit_log
WHERE  performed_at > SYSTIMESTAMP - INTERVAL '5' MINUTE AND table_name = 'DONOR_RECALLS'
GROUP  BY performed_by, table_name, operation, outcome;

SPOOL OFF
