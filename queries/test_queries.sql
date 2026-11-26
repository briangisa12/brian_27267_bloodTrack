-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : test_queries.sql - joins, GROUP BY, subqueries and the views
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SPOOL screenshots/phase4/test_queries_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

PROMPT ===== Join 1: units issued, with component, donor and hospital (4 tables)
COLUMN hospital_name FORMAT A20
COLUMN component_name FORMAT A22
SELECT i.issue_id, u.unit_id, c.component_name, dn.donor_id, h.hospital_name, i.issue_date
FROM   unit_issues i
JOIN   blood_units u     ON u.unit_id = i.unit_id
JOIN   component_types c ON c.component_code = u.component_code
JOIN   donations dn      ON dn.donation_id = u.donation_id
JOIN   hospitals h       ON h.hospital_id = i.hospital_id
ORDER  BY i.issue_id;

PROMPT ===== Join 2: open expiry alerts with days left on the alert date
SELECT a.alert_id, u.unit_id, u.component_code, u.expiry_date, u.expiry_date - a.alert_date AS days_left
FROM   expiry_alerts a JOIN blood_units u ON u.unit_id = a.unit_id
WHERE  a.status = 'OPEN'
ORDER  BY days_left, u.unit_id
FETCH FIRST 10 ROWS ONLY;

PROMPT ===== GROUP BY 1: donations per year
SELECT EXTRACT(YEAR FROM donation_date) AS year, COUNT(*) AS donations, SUM(volume_cc) / 1000 AS litres
FROM   donations GROUP BY EXTRACT(YEAR FROM donation_date) ORDER BY year;

PROMPT ===== GROUP BY 2: March 2007 recall outcome by number of past donations (with HAVING)
SELECT CASE WHEN s.donations = 1 THEN '1' WHEN s.donations <= 5 THEN '2-5'
            WHEN s.donations <= 10 THEN '6-10' ELSE '11+' END AS past_donations,
       COUNT(*) AS donors,
       SUM(CASE WHEN r.outcome = 'DONATED' THEN 1 ELSE 0 END) AS returned,
       ROUND(100 * AVG(CASE WHEN r.outcome = 'DONATED' THEN 1 ELSE 0 END), 1) AS return_rate_pct
FROM   vw_donor_summary s JOIN donor_recalls r ON r.donor_id = s.donor_id
GROUP  BY CASE WHEN s.donations = 1 THEN '1' WHEN s.donations <= 5 THEN '2-5'
               WHEN s.donations <= 10 THEN '6-10' ELSE '11+' END
HAVING COUNT(*) >= 10
ORDER  BY MIN(s.donations);

PROMPT ===== Subquery 1: donors eligible on the reference date (last donation 56+ days before) who did NOT return
SELECT COUNT(*) AS eligible_not_returned
FROM   donors d
WHERE  (SELECT MAX(donation_date) FROM donations dn WHERE dn.donor_id = d.donor_id) <= DATE '2007-03-01' - 56
AND    d.donor_id IN (SELECT donor_id FROM donor_recalls WHERE outcome = 'NOT_DONATED');

PROMPT ===== Subquery 2: donors with more donations than the average donor (top 10)
SELECT donor_id, donations, first_donation, last_donation
FROM   vw_donor_summary
WHERE  donations > (SELECT AVG(donations) FROM vw_donor_summary)
ORDER  BY donations DESC, donor_id
FETCH FIRST 10 ROWS ONLY;

PROMPT ===== Subquery 3: components with no AVAILABLE unit (NOT EXISTS)
SELECT c.component_code, c.component_name
FROM   component_types c
WHERE  NOT EXISTS (SELECT 1 FROM blood_units u WHERE u.component_code = c.component_code AND u.status = 'AVAILABLE');

PROMPT ===== View: vw_donation_history (donor 2)
SELECT donor_id, donation_id, donation_date, volume_cc, is_date_estimated, site_name
FROM   vw_donation_history WHERE donor_id = 2 ORDER BY donation_id;

PROMPT ===== View: vw_unit_stock (first 10 units to expire)
SELECT unit_id, component_name, status, expiry_date, donation_date, donor_id
FROM   vw_unit_stock ORDER BY expiry_date, unit_id FETCH FIRST 10 ROWS ONLY;

PROMPT ===== View: vw_stock_summary
SELECT * FROM vw_stock_summary ORDER BY component_code, status;

PROMPT ===== View: vw_donor_summary (first 5 donors)
SELECT * FROM vw_donor_summary WHERE donor_id <= 5 ORDER BY donor_id;

PROMPT ===== View: vw_available_units (count per component)
SELECT component_code, COUNT(*) AS available_units FROM vw_available_units GROUP BY component_code ORDER BY 1;

PROMPT ===== View: vw_recall_report (outcome counts)
SELECT campaign_name, outcome, COUNT(*) AS donors FROM vw_recall_report GROUP BY campaign_name, outcome ORDER BY outcome;

SPOOL OFF
