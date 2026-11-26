-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 03_indexes.sql - indexes on foreign keys and searched columns
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- All indexes go to the Phase III index tablespace bloodtrack_idx.
-- Foreign keys already covered by the leading column of a UNIQUE index
-- (created in 02_constraints.sql) are not indexed twice:
--   donations.donor_id       -> uq_donations_donor_date (donor_id, donation_date)
--   blood_units.donation_id  -> uq_blood_units_donation_component (donation_id, ...)
--   unit_issues.unit_id      -> uq_unit_issues_unit_id
--   donor_recalls.donor_id   -> uq_donor_recalls_donor_campaign (donor_id, ...)
--   expiry_alerts.unit_id    -> uq_expiry_alerts_unit_date (unit_id, alert_date)

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase4/03_indexes_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- FK: join donations to their site
CREATE INDEX idx_donations_site_id ON donations (site_id) TABLESPACE bloodtrack_idx;
-- Searched column: reports and recall rules filter donations by date range
CREATE INDEX idx_donations_donation_date ON donations (donation_date) TABLESPACE bloodtrack_idx;
-- FK + composite: FEFO lookup "available RBC units, earliest expiry first";
-- its leading column also indexes the FK blood_units.component_code
CREATE INDEX idx_blood_units_component_status_expiry
  ON blood_units (component_code, status, expiry_date) TABLESPACE bloodtrack_idx;
-- Composite: nightly job finds AVAILABLE units expiring within 3 days
CREATE INDEX idx_blood_units_status_expiry ON blood_units (status, expiry_date) TABLESPACE bloodtrack_idx;
-- FK: issues per hospital
CREATE INDEX idx_unit_issues_hospital_id ON unit_issues (hospital_id) TABLESPACE bloodtrack_idx;
-- FK: entries of a campaign (and fast CASCADE delete of a campaign)
CREATE INDEX idx_donor_recalls_campaign_id ON donor_recalls (campaign_id) TABLESPACE bloodtrack_idx;
-- FK: campaigns targeting a component (and fast SET NULL on delete)
CREATE INDEX idx_recall_campaigns_component_code ON recall_campaigns (component_code) TABLESPACE bloodtrack_idx;
-- Unique function-based: hospital names are unique regardless of letter case
-- ("City Hospital" and "CITY HOSPITAL" cannot both exist) and searches by UPPER(name) use it
CREATE UNIQUE INDEX idx_hospitals_upper_name ON hospitals (UPPER(hospital_name)) TABLESPACE bloodtrack_idx;
-- Searched column: audit reports filter by time
CREATE INDEX idx_audit_log_performed_at ON audit_log (performed_at) TABLESPACE bloodtrack_idx;

COLUMN index_name FORMAT A42
COLUMN table_name FORMAT A18
COLUMN columns FORMAT A45
SELECT i.index_name, i.table_name, i.uniqueness, i.index_type, i.tablespace_name,
       LISTAGG(c.column_name, ', ') WITHIN GROUP (ORDER BY c.column_position) AS columns
FROM   user_indexes i JOIN user_ind_columns c ON c.index_name = i.index_name
GROUP  BY i.index_name, i.table_name, i.uniqueness, i.index_type, i.tablespace_name
ORDER  BY i.table_name, i.index_name;

SPOOL OFF
