-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : innovation/02_create_job.sql - schedule pr_nightly_run every night
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Tool: Oracle DBMS_SCHEDULER (inside the PDB, no external service).
-- The job runs as its owner BRIAN_ADMIN, so no password is stored anywhere.

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase7/02_create_job_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

BEGIN
  FOR j IN (SELECT job_name FROM user_scheduler_jobs WHERE job_name = 'BLOODTRACK_NIGHTLY_JOB') LOOP
    DBMS_SCHEDULER.DROP_JOB('BLOODTRACK_NIGHTLY_JOB', force => TRUE);
  END LOOP;

  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'BLOODTRACK_NIGHTLY_JOB',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PR_NIGHTLY_RUN',
    start_date      => TRUNC(SYSTIMESTAMP) + 1,               -- tonight 00:00
    repeat_interval => 'FREQ=DAILY; BYHOUR=0; BYMINUTE=0; BYSECOND=0',
    enabled         => TRUE,
    comments        => 'Nightly: mark expired units, raise expiry alerts, build donor recall list');
END;
/

COLUMN job_name FORMAT A24
COLUMN repeat_interval FORMAT A46
COLUMN next_run FORMAT A20
SELECT job_name, enabled, state, repeat_interval,
       TO_CHAR(next_run_date, 'YYYY-MM-DD HH24:MI') AS next_run
FROM   user_scheduler_jobs WHERE job_name = 'BLOODTRACK_NIGHTLY_JOB';

SPOOL OFF
