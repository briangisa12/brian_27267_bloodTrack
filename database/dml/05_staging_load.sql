-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 05_staging_load.sql - load the raw file into a text staging table
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Tool: SQL*Loader (control file database/dml/transfusion.ctl).
-- All staging columns are VARCHAR2 so no row can be rejected by type.

SET ECHO ON
SET VERIFY OFF
SET LINESIZE 200
SPOOL screenshots/phase4/05_staging_load_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name = 'STG_TRANSFUSION') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE stg_transfusion PURGE';
  END LOOP;
END;
/

CREATE TABLE stg_transfusion (
  file_line_no    VARCHAR2(10),   -- physical line in the file (line 1 = header)
  recency_txt     VARCHAR2(20),
  frequency_txt   VARCHAR2(20),
  monetary_txt    VARCHAR2(20),
  time_txt        VARCHAR2(20),
  donated_mar_txt VARCHAR2(20)
) TABLESPACE bloodtrack_data;

HOST sqlldr userid=brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db control=database/dml/transfusion.ctl log=screenshots/phase4/05_sqlldr.log bad=screenshots/phase4/05_sqlldr.bad silent=header,feedback

-- Rows loaded (expected 748) and a look at the raw text, spaces kept
SELECT COUNT(*) AS staged_rows FROM stg_transfusion;
SELECT file_line_no, '[' || recency_txt || ']' AS recency, '[' || frequency_txt || ']' AS frequency,
       '[' || monetary_txt || ']' AS monetary, '[' || time_txt || ']' AS time,
       '[' || donated_mar_txt || ']' AS donated_mar
FROM   stg_transfusion
WHERE  TO_NUMBER(file_line_no) <= 6
ORDER  BY TO_NUMBER(file_line_no);

SPOOL OFF
