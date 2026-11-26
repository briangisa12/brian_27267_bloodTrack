-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 04_views.sql - reporting, summary and protected views
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase4/04_views_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- Reporting view: one readable row per donation (donor + donation + site)
CREATE OR REPLACE VIEW vw_donation_history AS
SELECT d.donor_id, d.source_row_no, d.status AS donor_status,
       dn.donation_id, dn.donation_date, dn.volume_cc, dn.is_date_estimated,
       dn.screening_result, s.site_name, s.city
FROM   donors d
JOIN   donations dn     ON dn.donor_id = d.donor_id
JOIN   donation_sites s ON s.site_id   = dn.site_id;

-- Reporting view: every blood unit with its component, donation and donor
CREATE OR REPLACE VIEW vw_unit_stock AS
SELECT u.unit_id, u.component_code, c.component_name, u.status, u.expiry_date,
       dn.donation_id, dn.donation_date, dn.donor_id,
       u.expiry_date - dn.donation_date AS shelf_life_days
FROM   blood_units u
JOIN   component_types c ON c.component_code = u.component_code
JOIN   donations dn      ON dn.donation_id   = u.donation_id;

-- Summary view (GROUP BY): stock per component and status with the next expiry date
CREATE OR REPLACE VIEW vw_stock_summary AS
SELECT c.component_code, c.component_name, u.status,
       COUNT(*) AS units, MIN(u.expiry_date) AS next_expiry, MAX(u.expiry_date) AS last_expiry
FROM   blood_units u
JOIN   component_types c ON c.component_code = u.component_code
GROUP  BY c.component_code, c.component_name, u.status;

-- Summary view (GROUP BY): donation history per donor, rebuilding the raw
-- Frequency, Monetary and first/last donation from the 3NF tables
CREATE OR REPLACE VIEW vw_donor_summary AS
SELECT d.donor_id, d.source_row_no,
       COUNT(dn.donation_id) AS donations, SUM(dn.volume_cc) AS total_cc,
       MIN(dn.donation_date) AS first_donation, MAX(dn.donation_date) AS last_donation
FROM   donors d
LEFT JOIN donations dn ON dn.donor_id = d.donor_id
GROUP  BY d.donor_id, d.source_row_no;

-- Protected view WITH CHECK OPTION: the inventory screen works only on
-- AVAILABLE units. Rows can be updated through it, but never changed into
-- something the view cannot see (e.g. status ISSUED must go through the
-- issue procedure, not through this view).
CREATE OR REPLACE VIEW vw_available_units AS
SELECT unit_id, donation_id, component_code, expiry_date, status
FROM   blood_units
WHERE  status = 'AVAILABLE'
WITH CHECK OPTION CONSTRAINT ck_vw_available_units_status;

-- Protected view WITH READ ONLY: managers see recall results but cannot
-- change outcomes recorded by recall officers.
CREATE OR REPLACE VIEW vw_recall_report AS
SELECT rc.campaign_name, rc.campaign_type, rc.start_date,
       dr.donor_id, dr.return_score, dr.outcome, dr.contacted_on
FROM   donor_recalls dr
JOIN   recall_campaigns rc ON rc.campaign_id = dr.campaign_id
WITH READ ONLY CONSTRAINT ro_vw_recall_report;

SELECT view_name FROM user_views ORDER BY view_name;

SPOOL OFF
