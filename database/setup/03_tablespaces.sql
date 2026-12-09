-- =====================================================================
-- Name     : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group    : Wednesday Group C (wed)
-- Project  : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script   : 03_tablespaces.sql - data, index and temporary tablespaces
-- Run as   : brian_admin in the PDB, from the repository root folder
--            sqlplus brian_admin/<your_password>@//localhost:1521/wed_27267_brian_bloodtrack_db @database/setup/03_tablespaces.sql
-- =====================================================================

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase3/03_tablespaces_output.txt

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS container,
       TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS run_at
FROM   dual;

-- Data tablespace: tables
CREATE TABLESPACE bloodtrack_data
  DATAFILE 'C:\APP\ORACLE\ORADATA\FREE\WED_27267_BRIAN_BLOODTRACK_DB\BLOODTRACK_DATA01.DBF'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Index tablespace: indexes, kept apart from the table data
CREATE TABLESPACE bloodtrack_idx
  DATAFILE 'C:\APP\ORACLE\ORADATA\FREE\WED_27267_BRIAN_BLOODTRACK_DB\BLOODTRACK_IDX01.DBF'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Temporary tablespace: sorting and hashing during queries
CREATE TEMPORARY TABLESPACE bloodtrack_temp
  TEMPFILE 'C:\APP\ORACLE\ORADATA\FREE\WED_27267_BRIAN_BLOODTRACK_DB\BLOODTRACK_TEMP01.DBF'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Defaults and quotas for the admin user
ALTER USER brian_admin
  DEFAULT TABLESPACE bloodtrack_data
  TEMPORARY TABLESPACE bloodtrack_temp
  QUOTA UNLIMITED ON bloodtrack_data
  QUOTA UNLIMITED ON bloodtrack_idx;

SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users
WHERE  username = 'BRIAN_ADMIN';

SELECT tablespace_name, max_bytes
FROM   dba_ts_quotas
WHERE  username = 'BRIAN_ADMIN'
ORDER  BY tablespace_name;

SPOOL OFF
