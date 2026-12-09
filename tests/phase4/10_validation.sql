-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 10_validation.sql - row counts, orphans, constraint state, round-trip
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SPOOL screenshots/phase4/10_validation_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

PROMPT ===== 1. Row counts: staging vs tables
COLUMN check_name FORMAT A55
SELECT 'Staged rows'                                         AS check_name, COUNT(*) AS value FROM stg_transfusion UNION ALL
SELECT 'Cleaned rows',                                                    COUNT(*) FROM stg_clean UNION ALL
SELECT 'DONORS (expect = staged rows)',                                   COUNT(*) FROM donors UNION ALL
SELECT 'DONOR_RECALLS (expect = staged rows)',                            COUNT(*) FROM donor_recalls UNION ALL
SELECT 'Sum of Frequency in staging',                                     SUM(frequency_n) FROM stg_clean UNION ALL
SELECT 'DONATIONS (expect = sum of Frequency)',                           COUNT(*) FROM donations UNION ALL
SELECT 'Donors who donated in March 2007 (staging)',                      SUM(donated_mar) FROM stg_clean UNION ALL
SELECT 'DONOR_RECALLS outcome DONATED',                                   COUNT(*) FROM donor_recalls WHERE outcome = 'DONATED';
PROMPT Differences explained: one staged row = one donor; it becomes Frequency donation rows,
PROMPT so DONATIONS (4125) is larger than the staging table (748). Monetary is not loaded (derived).

PROMPT ===== 2. Orphans: child rows without a parent (all must be 0)
SELECT 'donations -> donors'            AS relationship, COUNT(*) AS orphans FROM donations d WHERE NOT EXISTS (SELECT 1 FROM donors p WHERE p.donor_id = d.donor_id) UNION ALL
SELECT 'donations -> donation_sites',   COUNT(*) FROM donations d WHERE NOT EXISTS (SELECT 1 FROM donation_sites p WHERE p.site_id = d.site_id) UNION ALL
SELECT 'blood_units -> donations',      COUNT(*) FROM blood_units u WHERE NOT EXISTS (SELECT 1 FROM donations p WHERE p.donation_id = u.donation_id) UNION ALL
SELECT 'blood_units -> component_types',COUNT(*) FROM blood_units u WHERE NOT EXISTS (SELECT 1 FROM component_types p WHERE p.component_code = u.component_code) UNION ALL
SELECT 'unit_issues -> blood_units',    COUNT(*) FROM unit_issues i WHERE NOT EXISTS (SELECT 1 FROM blood_units p WHERE p.unit_id = i.unit_id) UNION ALL
SELECT 'unit_issues -> hospitals',      COUNT(*) FROM unit_issues i WHERE NOT EXISTS (SELECT 1 FROM hospitals p WHERE p.hospital_id = i.hospital_id) UNION ALL
SELECT 'expiry_alerts -> blood_units',  COUNT(*) FROM expiry_alerts a WHERE NOT EXISTS (SELECT 1 FROM blood_units p WHERE p.unit_id = a.unit_id) UNION ALL
SELECT 'donor_recalls -> donors',       COUNT(*) FROM donor_recalls r WHERE NOT EXISTS (SELECT 1 FROM donors p WHERE p.donor_id = r.donor_id) UNION ALL
SELECT 'donor_recalls -> campaigns',    COUNT(*) FROM donor_recalls r WHERE NOT EXISTS (SELECT 1 FROM recall_campaigns p WHERE p.campaign_id = r.campaign_id) UNION ALL
SELECT 'recall_campaigns -> components',COUNT(*) FROM recall_campaigns c WHERE c.component_code IS NOT NULL AND NOT EXISTS (SELECT 1 FROM component_types p WHERE p.component_code = c.component_code);

PROMPT ===== 3. Constraint state (expect only ENABLED / VALIDATED on tables, and 0 system names)
SELECT CASE WHEN constraint_type IN ('V','O') THEN 'view constraint' ELSE 'table constraint' END AS kind,
       status, validated, COUNT(*) AS constraints
FROM   user_constraints WHERE table_name NOT LIKE 'STG%'
GROUP  BY CASE WHEN constraint_type IN ('V','O') THEN 'view constraint' ELSE 'table constraint' END, status, validated;
PROMPT View constraints (WITH CHECK OPTION, WITH READ ONLY) are always reported NOT VALIDATED by Oracle:
PROMPT they are checked on each DML through the view, there are no existing rows to validate.
SELECT COUNT(*) AS system_named_constraints
FROM   user_constraints WHERE table_name NOT LIKE 'STG%' AND constraint_name LIKE 'SYS\_C%' ESCAPE '\';

PROMPT ===== 4. Round trip: rebuild the raw Frequency, Monetary and Recency from the 3NF tables
PROMPT (mismatches must be 0; Time is checked for the SPREAD rows, whose first date is exact)
SELECT SUM(CASE WHEN s.donations <> c.frequency_n THEN 1 ELSE 0 END) AS frequency_mismatch,
       SUM(CASE WHEN s.total_cc  <> c.monetary_cc THEN 1 ELSE 0 END) AS monetary_mismatch,
       SUM(CASE WHEN s.last_donation <> ADD_MONTHS(DATE '2007-03-01', -c.recency_m) THEN 1 ELSE 0 END) AS recency_mismatch,
       SUM(CASE WHEN c.date_rule = 'SPREAD'
                 AND s.first_donation <> ADD_MONTHS(DATE '2007-03-01', -c.time_m) THEN 1 ELSE 0 END) AS time_mismatch
FROM   vw_donor_summary s JOIN stg_clean c ON c.source_row_no = s.source_row_no;

PROMPT ===== 5. Demo record: raw row 2 traced into the tables
SELECT * FROM stg_transfusion WHERE file_line_no = '3';
SELECT donor_id, source_row_no, status FROM donors WHERE source_row_no = 2;
SELECT donation_id, donation_date, volume_cc, is_date_estimated FROM donations WHERE donor_id = 2 ORDER BY donation_id;
SELECT * FROM vw_donor_summary WHERE donor_id = 2;
SELECT recall_id, campaign_id, outcome FROM donor_recalls WHERE donor_id = 2;
SELECT unit_id, donation_id, component_code, expiry_date, status FROM blood_units
WHERE  donation_id IN (SELECT donation_id FROM donations WHERE donor_id = 2) ORDER BY unit_id;

SPOOL OFF
