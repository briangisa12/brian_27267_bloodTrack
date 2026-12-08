-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 03_simple_triggers.sql - weekday/holiday rule on 9 tables
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- One simple BEFORE statement-level trigger per protected table. It fires
-- once per INSERT/UPDATE/DELETE statement (not once per row), calls the
-- shared rule and logs the attempt. BLOOD_UNITS uses the compound trigger
-- in 04_compound_trigger.sql instead.
-- Note: re-running database/ddl/01_create_tables.sql drops the tables and
-- these triggers with them; run this script again afterwards.

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase6/03_simple_triggers_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

CREATE OR REPLACE TRIGGER trg_donation_sites_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON donation_sites
BEGIN
  pr_check_dml_rule('DONATION_SITES', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_component_types_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON component_types
BEGIN
  pr_check_dml_rule('COMPONENT_TYPES', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_hospitals_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON hospitals
BEGIN
  pr_check_dml_rule('HOSPITALS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_donors_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON donors
BEGIN
  pr_check_dml_rule('DONORS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_recall_campaigns_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON recall_campaigns
BEGIN
  pr_check_dml_rule('RECALL_CAMPAIGNS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_donations_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON donations
BEGIN
  pr_check_dml_rule('DONATIONS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_unit_issues_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON unit_issues
BEGIN
  pr_check_dml_rule('UNIT_ISSUES', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_donor_recalls_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON donor_recalls
BEGIN
  pr_check_dml_rule('DONOR_RECALLS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
CREATE OR REPLACE TRIGGER trg_expiry_alerts_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON expiry_alerts
BEGIN
  pr_check_dml_rule('EXPIRY_ALERTS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/

SELECT trigger_name, table_name, trigger_type, triggering_event, status
FROM   user_triggers ORDER BY table_name;

SPOOL OFF
