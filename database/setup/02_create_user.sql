-- =====================================================================
-- Name     : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group    : Wednesday Group C (wed)
-- Project  : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script   : 02_create_user.sql - PDB admin user with the DBA role
-- Run as   : SYSDBA, from the repository root folder
--            sqlplus / as sysdba @database/setup/02_create_user.sql
-- =====================================================================
-- brian_admin was created by the ADMIN USER clause in 01_create_pdb.sql
-- (Oracle needs it to create a PDB from the seed). This script grants the
-- DBA role inside the PDB and then connects as the user to prove it works.
-- Password = first name: lab-only convention, never on a real system.

SET ECHO ON
SET VERIFY OFF
SET LINESIZE 200
SPOOL screenshots/phase3/02_create_user_output.txt

ALTER SESSION SET CONTAINER = wed_27267_brian_bloodtrack_db;

GRANT DBA TO brian_admin;
GRANT CREATE SESSION TO brian_admin;

SELECT grantee, granted_role
FROM   dba_role_privs
WHERE  grantee = 'BRIAN_ADMIN'
ORDER  BY granted_role;

-- Connect as the admin user to the PDB and confirm the connection
CONNECT brian_admin/&&admin_pwd@//localhost:1521/wed_27267_brian_bloodtrack_db

SELECT SYS_CONTEXT('USERENV', 'SESSION_USER') AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME')     AS container,
       TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS connected_at
FROM   dual;

SPOOL OFF
