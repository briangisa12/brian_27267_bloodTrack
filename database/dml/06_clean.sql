-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 06_clean.sql - clean the staged text and record every step
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Each step writes how many rows it changed into stg_cleaning_log.
-- Cleaned, typed rows go to stg_clean; stg_transfusion keeps the text.

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
SPOOL screenshots/phase4/06_clean_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name IN ('STG_CLEAN','STG_CLEANING_LOG')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' PURGE';
  END LOOP;
END;
/

CREATE TABLE stg_cleaning_log (
  step_no      NUMBER(2),
  step_name    VARCHAR2(60),
  rows_changed NUMBER(6),
  note         VARCHAR2(300)
) TABLESPACE bloodtrack_data;

CREATE TABLE stg_clean (
  source_row_no  NUMBER(4),     -- data row 1..748 (file line - 1)
  recency_m      NUMBER(3),     -- months since last donation
  frequency_n    NUMBER(3),     -- number of donations
  monetary_cc    NUMBER(6),     -- total c.c. (only used for a check)
  time_m         NUMBER(3),     -- months since first donation
  donated_mar    NUMBER(1),     -- 1 / 0
  date_rule      VARCHAR2(12),  -- SINGLE, SPREAD or SAME_MONTH
  short_gap_flag CHAR(1)        -- Y if average gap < 56 days
) TABLESPACE bloodtrack_data;

DECLARE
  n NUMBER;
  PROCEDURE log_step(p_no NUMBER, p_name VARCHAR2, p_rows NUMBER, p_note VARCHAR2) IS
  BEGIN
    INSERT INTO stg_cleaning_log VALUES (p_no, p_name, p_rows, p_note);
    DBMS_OUTPUT.PUT_LINE('Step ' || p_no || ' ' || p_name || ': ' || p_rows || ' rows');
  END;
BEGIN
  -- 1. Trim spaces (Recency and Time end with a space in the raw file)
  UPDATE stg_transfusion SET recency_txt = TRIM(recency_txt) WHERE recency_txt <> TRIM(recency_txt);
  n := SQL%ROWCOUNT;
  log_step(1, 'Trim Recency', n, 'Trailing space removed');
  UPDATE stg_transfusion SET time_txt = TRIM(time_txt) WHERE time_txt <> TRIM(time_txt);
  n := SQL%ROWCOUNT;
  log_step(2, 'Trim Time', n, 'Trailing space removed');
  UPDATE stg_transfusion
  SET    frequency_txt = TRIM(frequency_txt), monetary_txt = TRIM(monetary_txt), donated_mar_txt = TRIM(donated_mar_txt)
  WHERE  frequency_txt <> TRIM(frequency_txt) OR monetary_txt <> TRIM(monetary_txt) OR donated_mar_txt <> TRIM(donated_mar_txt);
  n := SQL%ROWCOUNT;
  log_step(3, 'Trim other fields', n, 'Nothing to trim');

  -- 2. Type check before conversion: every value must be a whole number
  SELECT COUNT(*) INTO n FROM stg_transfusion
  WHERE  VALIDATE_CONVERSION(recency_txt AS NUMBER) = 0 OR VALIDATE_CONVERSION(frequency_txt AS NUMBER) = 0
      OR VALIDATE_CONVERSION(monetary_txt AS NUMBER) = 0 OR VALIDATE_CONVERSION(time_txt AS NUMBER) = 0
      OR VALIDATE_CONVERSION(donated_mar_txt AS NUMBER) = 0;
  log_step(4, 'Rows failing number conversion', n, 'Must be 0 before converting');

  -- 3. Convert text to numbers into stg_clean
  INSERT INTO stg_clean (source_row_no, recency_m, frequency_n, monetary_cc, time_m, donated_mar)
  SELECT TO_NUMBER(file_line_no) - 1, TO_NUMBER(recency_txt), TO_NUMBER(frequency_txt),
         TO_NUMBER(monetary_txt), TO_NUMBER(time_txt), TO_NUMBER(donated_mar_txt)
  FROM   stg_transfusion;
  n := SQL%ROWCOUNT;
  log_step(5, 'Convert text to NUMBER', n, 'file line number minus header = source_row_no');

  -- 4. Spelling variants: the only coded field is the 0/1 flag
  SELECT COUNT(*) INTO n FROM stg_clean WHERE donated_mar NOT IN (0, 1);
  log_step(6, 'Merge spelling variants', n, 'No free-text categories; flag values outside 0/1 = ' || n);

  -- 5. Duplicates: identical rows are kept (no donor ID proves they are the same person)
  SELECT COUNT(*) - COUNT(DISTINCT recency_m || '-' || frequency_n || '-' || monetary_cc || '-' || time_m || '-' || donated_mar)
  INTO   n FROM stg_clean;
  log_step(7, 'Duplicate rows removed', 0, n || ' identical rows found and kept as separate donors');

  -- 6. Derived field check: Monetary must equal Frequency x 250 (then it is dropped)
  SELECT COUNT(*) INTO n FROM stg_clean WHERE monetary_cc <> frequency_n * 250;
  log_step(8, 'Monetary <> Frequency x 250', n, 'Monetary is derived and not loaded');

  -- 7. Rule for building donation dates
  UPDATE stg_clean SET date_rule = CASE
           WHEN frequency_n = 1      THEN 'SINGLE'
           WHEN time_m = recency_m   THEN 'SAME_MONTH'
           ELSE 'SPREAD' END;
  SELECT COUNT(*) INTO n FROM stg_clean WHERE date_rule = 'SAME_MONTH';
  log_step(9, 'Flag same-month donors', n, 'Several donations but first month = last month: spaced 7 days apart');

  -- 8. Flag histories whose average gap is under 56 days (kept, reported only)
  UPDATE stg_clean SET short_gap_flag = CASE
           WHEN frequency_n > 1 AND (time_m - recency_m) * 30.44 / (frequency_n - 1) < 56 THEN 'Y' ELSE 'N' END;
  SELECT COUNT(*) INTO n FROM stg_clean WHERE short_gap_flag = 'Y';
  log_step(10, 'Flag average gap < 56 days', n, 'Loaded as historical fact; eligibility trigger applies to new donations only');

  COMMIT;
END;
/

COLUMN step_name FORMAT A32
COLUMN note FORMAT A90
SELECT step_no, step_name, rows_changed, note FROM stg_cleaning_log ORDER BY step_no;

SELECT date_rule, COUNT(*) AS donors FROM stg_clean GROUP BY date_rule ORDER BY date_rule;
SELECT * FROM stg_clean WHERE source_row_no IN (1, 2, 3, 5) ORDER BY source_row_no;

SPOOL OFF
