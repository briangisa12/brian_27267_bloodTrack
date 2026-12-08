-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 02_safe_audit_search.sql - dynamic audit search, injection-proof
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Where SQL injection could happen: the Phase V procedures use only static
-- SQL with PL/SQL variables, which Oracle always binds, so they cannot be
-- injected. The one place that needs dynamic SQL is a flexible audit search
-- where the auditor chooses which column to sort by and types a user name.
-- Defences used here:
--   1. user-typed VALUES are passed as BIND variables (:b_user, :b_outcome),
--      never concatenated into the SQL text;
--   2. the only IDENTIFIER that is concatenated (sort column) must be in a
--      fixed allow-list and is checked with DBMS_ASSERT.SIMPLE_SQL_NAME;
--   3. the procedure runs with the owner's rights but only SELECTs, and the
--      auditor has no other way to reach the tables.

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase6/06_safe_audit_search_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

CREATE OR REPLACE FUNCTION fn_search_audit (
  p_user     IN VARCHAR2,                       -- typed by the auditor
  p_outcome  IN VARCHAR2 DEFAULT NULL,          -- ALLOWED / DENIED / NULL = both
  p_order_by IN VARCHAR2 DEFAULT 'PERFORMED_AT' -- column to sort by
) RETURN SYS_REFCURSOR IS
  c_result SYS_REFCURSOR;
  v_order  VARCHAR2(30) := UPPER(TRIM(p_order_by));
BEGIN
  IF v_order NOT IN ('PERFORMED_AT', 'TABLE_NAME', 'OPERATION', 'OUTCOME') THEN
    RAISE_APPLICATION_ERROR(-20110, 'Invalid sort column: ' || SUBSTR(p_order_by, 1, 40));
  END IF;
  v_order := DBMS_ASSERT.SIMPLE_SQL_NAME(v_order);   -- second guard on the identifier

  OPEN c_result FOR
    'SELECT audit_id, performed_by, table_name, operation, outcome,
            TO_CHAR(performed_at, ''YYYY-MM-DD HH24:MI:SS'') AS performed_at
     FROM   audit_log
     WHERE  performed_by = :b_user
     AND    (:b_outcome IS NULL OR outcome = :b_outcome)
     ORDER  BY ' || v_order || ', audit_id'
    USING UPPER(p_user), UPPER(p_outcome), UPPER(p_outcome);
  RETURN c_result;
END fn_search_audit;
/
SHOW ERRORS

GRANT EXECUTE ON fn_search_audit TO bloodtrack_auditor;

SELECT object_name, status FROM user_objects WHERE object_name = 'FN_SEARCH_AUDIT';

SPOOL OFF
