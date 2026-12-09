-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 09_cascade_tests.sql - demonstrate the delete rules
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION are each shown by
-- deleting a parent row and looking at its children. Everything is rolled back.
--
-- Key updates (Oracle has no ON UPDATE CASCADE):
--   All parent keys are surrogate identity numbers that never carry meaning,
--   so they never need to change. If a natural key must change (for example a
--   component code), it is done in one transaction: insert the parent with the
--   new key, update the child rows to point to it, then delete the old parent.
--   A trigger or a deferrable constraint could automate this, but is not needed here.

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SPOOL screenshots/phase4/09_cascade_tests_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

PROMPT ===== Rule 1 ON DELETE CASCADE: fk_expiry_alerts_blood_units
PROMPT Unit with an open expiry alert, before the delete:
COLUMN target_unit NEW_VALUE target_unit
SELECT MIN(unit_id) AS target_unit FROM expiry_alerts;
SELECT unit_id, component_code, expiry_date, status FROM blood_units WHERE unit_id = &target_unit;
SELECT alert_id, unit_id, alert_date, status FROM expiry_alerts WHERE unit_id = &target_unit;
DELETE FROM blood_units WHERE unit_id = &target_unit;
PROMPT After deleting the unit, its alerts were deleted too (expect 0):
SELECT COUNT(*) AS alerts_left FROM expiry_alerts WHERE unit_id = &target_unit;
ROLLBACK;

PROMPT ===== Rule 1b ON DELETE CASCADE (two levels): fk_blood_units_donations
PROMPT Donation whose units are not issued, before the delete:
COLUMN target_donation NEW_VALUE target_donation
SELECT MAX(donation_id) AS target_donation FROM blood_units
WHERE  unit_id NOT IN (SELECT unit_id FROM unit_issues);
SELECT unit_id, component_code, status FROM blood_units WHERE donation_id = &target_donation;
DELETE FROM donations WHERE donation_id = &target_donation;
PROMPT After deleting the donation, its units were deleted too (expect 0):
SELECT COUNT(*) AS units_left FROM blood_units WHERE donation_id = &target_donation;
ROLLBACK;

PROMPT ===== Rule 2 ON DELETE SET NULL: fk_recall_campaigns_component_types
PROMPT A retired component (cryoprecipitate) targeted by an urgent campaign:
INSERT INTO component_types VALUES ('CRYO', 'Cryoprecipitate', 365);
INSERT INTO recall_campaigns (campaign_name, campaign_type, start_date, component_code)
VALUES ('Urgent CRYO test campaign', 'URGENT', DATE '2007-03-01', 'CRYO');
SELECT campaign_id, campaign_name, campaign_type, component_code
FROM   recall_campaigns WHERE campaign_name = 'Urgent CRYO test campaign';
DELETE FROM component_types WHERE component_code = 'CRYO';
PROMPT After deleting the component, the campaign is kept and its component_code is NULL:
SELECT campaign_id, campaign_name, campaign_type, NVL(component_code, '(null)') AS component_code
FROM   recall_campaigns WHERE campaign_name = 'Urgent CRYO test campaign';
ROLLBACK;

PROMPT ===== Rule 3 NO ACTION: fk_donations_donors
PROMPT Donor 1 has donations:
SELECT COUNT(*) AS donations_of_donor_1 FROM donations WHERE donor_id = 1;
PROMPT Deleting the donor must be rejected (expect ORA-02292 fk_donations_donors):
DELETE FROM donors WHERE donor_id = 1;
SELECT COUNT(*) AS donations_still_there FROM donations WHERE donor_id = 1;
ROLLBACK;

PROMPT ===== Rule 3b NO ACTION: fk_unit_issues_blood_units (issued unit is evidence)
COLUMN issued_unit NEW_VALUE issued_unit
SELECT MIN(unit_id) AS issued_unit FROM unit_issues;
PROMPT Deleting an issued unit must be rejected (expect ORA-02292 fk_unit_issues_blood_units):
DELETE FROM blood_units WHERE unit_id = &issued_unit;
ROLLBACK;

SPOOL OFF
