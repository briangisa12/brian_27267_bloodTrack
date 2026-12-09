-- =====================================================================
-- Name     : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group    : Wednesday Group C (wed)
-- Project  : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script   : 01_create_pdb.sql - create, open and save the state of the PDB
-- Run as   : SYSDBA in the CDB root, from the repository root folder
--            sqlplus / as sysdba @database/setup/01_create_pdb.sql
-- =====================================================================
-- PDB name rule: group_studentid_firstname_project_db, lowercase,
-- starts with a letter, 30 characters or fewer.
-- wed_27267_brian_bloodtrack_db = 29 characters.

SET ECHO ON
SET VERIFY OFF
SET LINESIZE 200
SPOOL screenshots/phase3/01_create_pdb_output.txt

SELECT TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- The PDB is created from the seed. Oracle requires an ADMIN USER clause,
-- so the project admin user brian_admin is created here (password = first
-- name, lab-only convention). 02_create_user.sql gives it the DBA role.
CREATE PLUGGABLE DATABASE wed_27267_brian_bloodtrack_db
  ADMIN USER brian_admin IDENTIFIED BY "&&admin_pwd"
  FILE_NAME_CONVERT = ('C:\APP\ORACLE\ORADATA\FREE\PDBSEED\',
                       'C:\APP\ORACLE\ORADATA\FREE\WED_27267_BRIAN_BLOODTRACK_DB\');

-- Open it and save the state so it opens automatically after a restart
ALTER PLUGGABLE DATABASE wed_27267_brian_bloodtrack_db OPEN;
ALTER PLUGGABLE DATABASE wed_27267_brian_bloodtrack_db SAVE STATE;

-- HTTPS port for Enterprise Manager Express: 55 + last two digits of 27267 = 5567.
-- Note: EM Express was removed in Oracle 23ai/26ai, so this port answers but
-- shows no EM console. The evidence screenshots use SQL Developer's DBA panel,
-- as the brief allows.
ALTER SESSION SET CONTAINER = wed_27267_brian_bloodtrack_db;
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5567);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS https_port FROM dual;
ALTER SESSION SET CONTAINER = CDB$ROOT;

SHOW PDBS

SELECT name, open_mode, restricted
FROM   v$pdbs
WHERE  name = UPPER('wed_27267_brian_bloodtrack_db');

SELECT con_name, instance_name, state
FROM   dba_pdb_saved_states
WHERE  con_name = UPPER('wed_27267_brian_bloodtrack_db');

SPOOL OFF
