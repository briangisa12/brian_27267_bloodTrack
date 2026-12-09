-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : innovation/03_live_demo.sql - live demonstration of the nightly job
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Story: a donor gave blood 3 days ago, so tonight the platelet unit
-- (5-day shelf life) expires in 2 days. Instead of waiting for midnight we
-- ask the scheduler to run the job NOW, then look at what it did.

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON
COLUMN message FORMAT A90 WORD_WRAPPED
SPOOL screenshots/phase7/03_live_demo_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS DY') AS run_at FROM dual;

PROMPT ===== 1. The job exists and is scheduled every night
SELECT job_name, enabled, state, TO_CHAR(next_run_date, 'YYYY-MM-DD HH24:MI') AS next_run
FROM   user_scheduler_jobs WHERE job_name = 'BLOODTRACK_NIGHTLY_JOB';

PROMPT ===== 2. Record a donation made 3 days ago (next donor without a recent donation, Hsin-Chu centre)
COLUMN demo_donor NEW_VALUE demo_donor
SELECT MIN(d.donor_id) AS demo_donor FROM donors d
WHERE  NOT EXISTS (SELECT 1 FROM donations x WHERE x.donor_id = d.donor_id AND x.donation_date > SYSDATE - 60)
AND    d.donor_id >= 2;
VARIABLE new_donation NUMBER
EXEC pr_record_donation(&demo_donor, 1, TRUNC(SYSDATE) - 3, :new_donation);
-- saved, as a clerk's work would be before midnight (the job runs in its own transaction)
COMMIT;
PRINT new_donation
SELECT unit_id, component_code, expiry_date, expiry_date - TRUNC(SYSDATE) AS days_left, status
FROM   blood_units WHERE donation_id = :new_donation ORDER BY expiry_date;

PROMPT ===== 3. Business rule: the same donor cannot give blood again today (expect ORA-20120)
EXEC pr_record_donation(&demo_donor, 1, TRUNC(SYSDATE), :new_donation);

PROMPT ===== 4. Run the nightly job NOW (exactly what the scheduler does at 00:00)
EXEC DBMS_SCHEDULER.RUN_JOB('BLOODTRACK_NIGHTLY_JOB', use_current_session => TRUE);

PROMPT ===== 5. What the job did: the manager summary
SELECT run_id, run_started, status, units_expired, alerts_created, donors_recalled,
       units_in_stock, open_alerts, denied_attempts_24h, message
FROM   vw_manager_summary ORDER BY run_id DESC FETCH FIRST 3 ROWS ONLY;

PROMPT ===== 6. The expiry alert it raised for the new platelet unit
SELECT a.alert_id, a.unit_id, u.component_code, u.expiry_date, a.status
FROM   expiry_alerts a JOIN blood_units u ON u.unit_id = a.unit_id
WHERE  u.donation_id = :new_donation;

PROMPT ===== 7. Tonight's donor recall list (top 10 of the campaign it created)
SELECT r.recall_id, r.donor_id, r.return_score, r.outcome, c.campaign_name
FROM   donor_recalls r JOIN recall_campaigns c ON c.campaign_id = r.campaign_id
WHERE  c.campaign_name = 'Nightly recall ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD')
ORDER  BY r.return_score DESC, r.recall_id FETCH FIRST 10 ROWS ONLY;

PROMPT ===== 8. Scheduler history and the audit rows the job left
SELECT log_id, status, TO_CHAR(actual_start_date, 'YYYY-MM-DD HH24:MI:SS') AS started, run_duration
FROM   user_scheduler_job_run_details WHERE job_name = 'BLOODTRACK_NIGHTLY_JOB'
ORDER  BY log_id DESC FETCH FIRST 3 ROWS ONLY;
SELECT performed_by, table_name, operation, outcome, message
FROM   audit_log ORDER BY audit_id DESC FETCH FIRST 5 ROWS ONLY;

SPOOL OFF
