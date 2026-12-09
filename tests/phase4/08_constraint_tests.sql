-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 08_constraint_tests.sql - prove every constraint type works
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Each test is an INSERT or UPDATE that must be REJECTED with the Oracle
-- error shown in the output. Nothing is kept (ROLLBACK after each test).

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SPOOL screenshots/phase4/08_constraint_tests_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

PROMPT ===== Test 1 PRIMARY KEY: a second RBC component (expect ORA-00001 pk_component_types)
INSERT INTO component_types VALUES ('RBC', 'Red cells duplicate', 42);
ROLLBACK;

PROMPT ===== Test 2 FOREIGN KEY: donation for a donor that does not exist (expect ORA-02291 fk_donations_donors)
INSERT INTO donations (donor_id, site_id, donation_date) VALUES (99999, 1, DATE '2007-03-02');
ROLLBACK;

PROMPT ===== Test 3 NOT NULL: blood unit without an expiry date (expect ORA-01400 nn_blood_units_expiry_date)
INSERT INTO blood_units (donation_id, component_code, expiry_date) VALUES (1, 'RBC', NULL);
ROLLBACK;

PROMPT ===== Test 4 UNIQUE: same donor twice in the same campaign (expect ORA-00001 uq_donor_recalls_donor_campaign)
INSERT INTO donor_recalls (donor_id, campaign_id) VALUES (1, 1);
ROLLBACK;

PROMPT ===== Test 5 UNIQUE (composite): same donor donating twice on one day (expect ORA-00001 uq_donations_donor_date)
INSERT INTO donations (donor_id, site_id, donation_date)
SELECT donor_id, site_id, donation_date FROM donations WHERE donation_id = 1;
ROLLBACK;

PROMPT ===== Test 6 CHECK: 900 c.c. donation (expect ORA-02290 ck_donations_volume_cc)
INSERT INTO donations (donor_id, site_id, donation_date, volume_cc) VALUES (1, 1, DATE '2007-03-02', 900);
ROLLBACK;

PROMPT ===== Test 7 CHECK (status list): unknown unit status (expect ORA-02290 ck_blood_units_status)
UPDATE blood_units SET status = 'LOST' WHERE unit_id = 1;
ROLLBACK;

PROMPT ===== Test 8 CHECK (business rule): deferred donor without a deferral end date (expect ORA-02290 ck_donors_deferred_until)
UPDATE donors SET status = 'DEFERRED' WHERE donor_id = 1;
ROLLBACK;

PROMPT ===== Test 9 UNIQUE function-based index: same hospital name in other letter case (expect ORA-00001 idx_hospitals_upper_name)
INSERT INTO hospitals (hospital_name, district) VALUES ('SAMPLE HOSPITAL A', 'Hsin-Chu City');
ROLLBACK;

PROMPT ===== Test 10 VIEW WITH CHECK OPTION: mark a unit ISSUED through vw_available_units (expect ORA-01402)
UPDATE vw_available_units SET status = 'ISSUED'
WHERE  unit_id = (SELECT MIN(unit_id) FROM vw_available_units);
ROLLBACK;

PROMPT ===== Test 11 VIEW WITH READ ONLY: change an outcome through vw_recall_report (expect ORA-42399)
UPDATE vw_recall_report SET outcome = 'DECLINED' WHERE donor_id = 1;
ROLLBACK;

PROMPT ===== Test 12 DEFAULT: insert a donation giving only donor, site and date (accepted; defaults filled)
INSERT INTO donations (donor_id, site_id, donation_date) VALUES (1, 1, DATE '2007-03-02');
SELECT donation_id, volume_cc, is_date_estimated, screening_result
FROM   donations WHERE donor_id = 1 AND donation_date = DATE '2007-03-02';
ROLLBACK;

PROMPT ===== Status of every constraint (all must be ENABLED and VALIDATED)
COLUMN constraint_name FORMAT A38
COLUMN table_name FORMAT A18
COLUMN type FORMAT A12
SELECT constraint_name,
       DECODE(constraint_type,'P','PRIMARY KEY','R','FOREIGN KEY','U','UNIQUE','C',
              CASE WHEN search_condition_vc LIKE '%IS NOT NULL' THEN 'NOT NULL' ELSE 'CHECK' END,
              'V','VIEW CHECK','O','READ ONLY') AS type,
       table_name, status, validated, delete_rule
FROM   user_constraints
WHERE  table_name NOT LIKE 'STG%'
ORDER  BY table_name, type, constraint_name;

PROMPT ===== Summary: constraints by type and state, and system-named constraints (must be 0)
SELECT DECODE(constraint_type,'P','PRIMARY KEY','R','FOREIGN KEY','U','UNIQUE','C','CHECK / NOT NULL',
              'V','VIEW CHECK','O','READ ONLY') AS type,
       status, validated, COUNT(*) AS constraints
FROM   user_constraints WHERE table_name NOT LIKE 'STG%'
GROUP  BY constraint_type, status, validated ORDER BY 1;
SELECT COUNT(*) AS system_named_constraints
FROM   user_constraints WHERE table_name NOT LIKE 'STG%' AND constraint_name LIKE 'SYS\_C%' ESCAPE '\';

SPOOL OFF
