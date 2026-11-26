-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : execution_plan.sql - plan of one query before and after an index
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Query: the FEFO lookup used when a hospital asks for red cells -
-- "the available RBC unit that expires first".
-- "Before" = composite index made INVISIBLE (the optimizer ignores it),
-- "after"  = index VISIBLE again. Nothing else changes between the two plans.
-- Expected: before = full table scan + SORT; after = index range scan that
-- already returns rows in expiry order, so the SORT step disappears.

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SPOOL screenshots/phase4/execution_plan_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

PROMPT ===== BEFORE: idx_blood_units_component_status_expiry not usable
ALTER INDEX idx_blood_units_component_status_expiry INVISIBLE;
EXPLAIN PLAN SET STATEMENT_ID = 'before' FOR
SELECT unit_id, expiry_date
FROM   blood_units
WHERE  component_code = 'RBC' AND status = 'AVAILABLE'
ORDER  BY expiry_date
FETCH FIRST 1 ROWS ONLY;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'before', 'BASIC +ROWS +COST'));

PROMPT ===== AFTER: idx_blood_units_component_status_expiry visible
ALTER INDEX idx_blood_units_component_status_expiry VISIBLE;
EXPLAIN PLAN SET STATEMENT_ID = 'after' FOR
SELECT unit_id, expiry_date
FROM   blood_units
WHERE  component_code = 'RBC' AND status = 'AVAILABLE'
ORDER  BY expiry_date
FETCH FIRST 1 ROWS ONLY;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'after', 'BASIC +ROWS +COST'));

PROMPT ===== Result of the query
SELECT unit_id, expiry_date FROM blood_units
WHERE  component_code = 'RBC' AND status = 'AVAILABLE'
ORDER  BY expiry_date FETCH FIRST 1 ROWS ONLY;

SPOOL OFF
