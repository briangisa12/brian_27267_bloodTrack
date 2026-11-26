-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 07_load_tables.sql - move cleaned data into the 3NF tables
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Parent tables first, then child tables, so every foreign key finds its parent.
-- Reference date: 1 March 2007 (the "March 2007" of the dataset).
-- Donation dates: first = reference - Time months, last = reference - Recency
-- months, the ones in between spaced evenly in days (is_date_estimated = Y).
-- Blood units: the raw file has none. A stock snapshot is created for the
-- reference date: for each donation, the components still within their shelf
-- life on 2007-03-01 (status AVAILABLE).
-- Hospitals and unit issues are SAMPLE rows so issue rules can be tested;
-- they are not from the dataset.

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase4/07_load_tables_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- ---------- 1. Parent / lookup tables ----------
INSERT INTO donation_sites (site_id, site_name, city, site_type)
VALUES (1, 'Hsin-Chu Blood Transfusion Service Center', 'Hsin-Chu City', 'CENTRE');
INSERT INTO donation_sites (site_id, site_name, city, site_type)
VALUES (2, 'University blood bus', 'Hsin-Chu City', 'MOBILE');

INSERT INTO component_types VALUES ('RBC', 'Red blood cells', 42);
INSERT INTO component_types VALUES ('PLT', 'Platelets', 5);
INSERT INTO component_types VALUES ('FFP', 'Fresh frozen plasma', 365);

INSERT INTO hospitals (hospital_id, hospital_name, district) VALUES (1, 'Sample Hospital A', 'Hsin-Chu City');
INSERT INTO hospitals (hospital_id, hospital_name, district) VALUES (2, 'Sample Hospital B', 'Hsin-Chu City');
INSERT INTO hospitals (hospital_id, hospital_name, district) VALUES (3, 'Sample Hospital C', 'Hsin-Chu County');

INSERT INTO recall_campaigns (campaign_id, campaign_name, campaign_type, start_date)
VALUES (1, 'March 2007 recall', 'ROUTINE', DATE '2007-03-01');

-- Fixed-date Rwanda public holidays (used by the Phase VI restriction rule)
INSERT INTO holidays VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays VALUES (DATE '2027-02-01', 'National Heroes'' Day');
INSERT INTO holidays VALUES (DATE '2027-04-07', 'Genocide against the Tutsi Memorial Day');
INSERT INTO holidays VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO holidays VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO holidays VALUES (DATE '2027-07-04', 'Liberation Day');
INSERT INTO holidays VALUES (DATE '2027-08-15', 'Assumption Day');

-- Donors: one per raw row, donor_id = raw row number
INSERT INTO donors (donor_id, source_row_no, status)
SELECT source_row_no, source_row_no, 'ACTIVE' FROM stg_clean;

-- ---------- 2. Child tables ----------
-- Donations: one row per donation (Frequency rows per donor)
INSERT INTO donations (donation_id, donor_id, site_id, donation_date, volume_cc, is_date_estimated, screening_result)
WITH nums AS (SELECT LEVEL AS k FROM dual CONNECT BY LEVEL <= 50),
     base AS (
       SELECT c.source_row_no, c.frequency_n AS f, c.date_rule, n.k,
              ADD_MONTHS(DATE '2007-03-01', -c.time_m)    AS first_d,
              ADD_MONTHS(DATE '2007-03-01', -c.recency_m) AS last_d
       FROM   stg_clean c JOIN nums n ON n.k <= c.frequency_n)
SELECT ROW_NUMBER() OVER (ORDER BY source_row_no, k),
       source_row_no, 1,
       CASE date_rule
         WHEN 'SINGLE'     THEN last_d
         WHEN 'SAME_MONTH' THEN last_d - 7 * (f - k)
         ELSE first_d + ROUND((k - 1) * (last_d - first_d) / (f - 1))
       END,
       250,
       CASE WHEN date_rule = 'SINGLE' THEN 'N'
            WHEN date_rule = 'SPREAD' AND k IN (1, f) THEN 'N'
            WHEN date_rule = 'SAME_MONTH' AND k = f THEN 'N'
            ELSE 'Y' END,
       'PASSED'
FROM   base;

-- Recall outcomes of the March 2007 campaign
INSERT INTO donor_recalls (recall_id, donor_id, campaign_id, outcome)
SELECT source_row_no, source_row_no, 1,
       CASE donated_mar WHEN 1 THEN 'DONATED' ELSE 'NOT_DONATED' END
FROM   stg_clean;

-- Stock snapshot on 2007-03-01: components still within shelf life
INSERT INTO blood_units (unit_id, donation_id, component_code, expiry_date, status)
SELECT ROW_NUMBER() OVER (ORDER BY d.donation_id, c.shelf_life_days),
       d.donation_id, c.component_code, d.donation_date + c.shelf_life_days, 'AVAILABLE'
FROM   donations d CROSS JOIN component_types c
WHERE  d.donation_date + c.shelf_life_days >= DATE '2007-03-01';

-- SAMPLE issues: the 6 red-cell units that expire first go to the sample hospitals
INSERT INTO unit_issues (issue_id, unit_id, hospital_id, issue_date, issued_by)
SELECT ROWNUM, unit_id, MOD(ROWNUM - 1, 3) + 1, DATE '2007-03-01', 'BRIAN_ADMIN'
FROM  (SELECT unit_id FROM blood_units WHERE component_code = 'RBC' ORDER BY expiry_date, unit_id)
WHERE ROWNUM <= 6;
UPDATE blood_units SET status = 'ISSUED' WHERE unit_id IN (SELECT unit_id FROM unit_issues);

-- Expiry alerts as the nightly job would raise them on 2007-03-01 (within 3 days)
INSERT INTO expiry_alerts (alert_id, unit_id, alert_date, status)
SELECT ROW_NUMBER() OVER (ORDER BY expiry_date, unit_id), unit_id, DATE '2007-03-01', 'OPEN'
FROM   blood_units
WHERE  status = 'AVAILABLE' AND expiry_date BETWEEN DATE '2007-03-01' AND DATE '2007-03-04';

COMMIT;

-- Identity columns continue after the loaded keys
ALTER TABLE donation_sites   MODIFY site_id     GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE hospitals        MODIFY hospital_id GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE donors           MODIFY donor_id    GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE recall_campaigns MODIFY campaign_id GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE donations        MODIFY donation_id GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE donor_recalls    MODIFY recall_id   GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE blood_units      MODIFY unit_id     GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE unit_issues      MODIFY issue_id    GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);
ALTER TABLE expiry_alerts    MODIFY alert_id    GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE);

-- Optimizer statistics so execution plans reflect the real data
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

COLUMN table_name FORMAT A20
SELECT 'DONATION_SITES' AS table_name, COUNT(*) AS row_count FROM donation_sites UNION ALL
SELECT 'COMPONENT_TYPES', COUNT(*) FROM component_types UNION ALL
SELECT 'HOSPITALS',       COUNT(*) FROM hospitals       UNION ALL
SELECT 'RECALL_CAMPAIGNS',COUNT(*) FROM recall_campaigns UNION ALL
SELECT 'HOLIDAYS',        COUNT(*) FROM holidays        UNION ALL
SELECT 'DONORS',          COUNT(*) FROM donors          UNION ALL
SELECT 'DONATIONS',       COUNT(*) FROM donations       UNION ALL
SELECT 'DONOR_RECALLS',   COUNT(*) FROM donor_recalls   UNION ALL
SELECT 'BLOOD_UNITS',     COUNT(*) FROM blood_units     UNION ALL
SELECT 'UNIT_ISSUES',     COUNT(*) FROM unit_issues     UNION ALL
SELECT 'EXPIRY_ALERTS',   COUNT(*) FROM expiry_alerts   UNION ALL
SELECT 'AUDIT_LOG',       COUNT(*) FROM audit_log;

SPOOL OFF
