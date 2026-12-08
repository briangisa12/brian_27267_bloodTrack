-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : phase6_audit_queries.sql - reports on the audit log
-- Run as    : brian_admin (or brian_auditor, prefixing brian_admin.) from the repo root
-- =====================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
COLUMN performed_by FORMAT A14
COLUMN table_name FORMAT A16
COLUMN message FORMAT A100 WORD_WRAPPED
SPOOL screenshots/phase6/10_audit_queries_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

PROMPT ===== 1. Attempts per user and outcome
SELECT performed_by, outcome, COUNT(*) AS attempts
FROM   audit_log GROUP BY performed_by, outcome ORDER BY performed_by, outcome;

PROMPT ===== 2. Denied attempts per table and operation
SELECT table_name, operation, COUNT(*) AS denied
FROM   audit_log WHERE outcome = 'DENIED'
GROUP  BY table_name, operation ORDER BY denied DESC, table_name;

PROMPT ===== 3. Denied attempts per reason (weekday, holiday, expired unit)
SELECT CASE WHEN message LIKE '%WEEKDAY%'        THEN 'Weekday'
            WHEN message LIKE '%PUBLIC HOLIDAY%' THEN 'Public holiday'
            WHEN message LIKE 'Issue blocked%'   THEN 'Expired unit issue'
            ELSE 'Other' END AS reason,
       COUNT(*) AS denied
FROM   audit_log WHERE outcome = 'DENIED'
GROUP  BY CASE WHEN message LIKE '%WEEKDAY%'        THEN 'Weekday'
               WHEN message LIKE '%PUBLIC HOLIDAY%' THEN 'Public holiday'
               WHEN message LIKE 'Issue blocked%'   THEN 'Expired unit issue'
               ELSE 'Other' END
ORDER  BY denied DESC;

PROMPT ===== 4. Last 15 attempts with their message
SELECT audit_id, performed_by, table_name, operation, outcome,
       TO_CHAR(performed_at, 'YYYY-MM-DD HH24:MI:SS') AS performed_at, message
FROM   audit_log ORDER BY audit_id DESC FETCH FIRST 15 ROWS ONLY;

PROMPT ===== 5. Attempts per day (activity trend)
SELECT TO_CHAR(TRUNC(performed_at), 'YYYY-MM-DD DY') AS day,
       SUM(CASE WHEN outcome = 'ALLOWED' THEN 1 ELSE 0 END) AS allowed,
       SUM(CASE WHEN outcome = 'DENIED'  THEN 1 ELSE 0 END) AS denied
FROM   audit_log GROUP BY TRUNC(performed_at) ORDER BY TRUNC(performed_at);

PROMPT ===== 6. Holidays of the upcoming month (what the rule will block next)
SELECT * FROM vw_upcoming_holidays;

SPOOL OFF
