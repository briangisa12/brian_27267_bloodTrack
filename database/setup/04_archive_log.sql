-- =====================================================================
-- Name     : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group    : Wednesday Group C (wed)
-- Project  : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script   : 04_archive_log.sql - check and (local install only) enable ARCHIVELOG
-- Run as   : SYSDBA in the CDB root, from the repository root folder
--            sqlplus / as sysdba @database/setup/04_archive_log.sql
-- =====================================================================
-- Why archive logging cannot be enabled for a single PDB:
--   All PDBs in a CDB share one set of online redo logs, written by the
--   CDB instance. Archiving copies those shared redo logs, so it is a
--   property of the whole CDB (V$DATABASE.LOG_MODE), not of one PDB.
--   Turning it on needs SYSDBA, the CDB in MOUNT state, and a restart that
--   affects every PDB. DO NOT run part B on the shared lab server.

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase3/04_archive_log_output.txt

-- ---------- Part A: show the current archive log mode ----------
SELECT TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST

-- ---------- Part B: enable ARCHIVELOG (own local installation only) ----------
-- Folder for the archived logs (it must exist before the database opens).
-- Placed on drive D: because C: has little free space; a full archive
-- destination would stop the database.
HOST mkdir D:\oracle_archivelog\FREE
ALTER SYSTEM SET log_archive_dest_1 = 'LOCATION=D:\oracle_archivelog\FREE' SCOPE = SPFILE;

SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
-- PDBs with a saved state (including ours) open again automatically

-- Prove it: mode is now ARCHIVELOG and a log switch creates an archive file
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST
ALTER SYSTEM SWITCH LOGFILE;
SELECT sequence#, name, TO_CHAR(completion_time, 'YYYY-MM-DD HH24:MI:SS') AS archived_at
FROM   v$archived_log
WHERE  completion_time > SYSDATE - 1/24
ORDER  BY sequence#;
SHOW PDBS

SPOOL OFF
