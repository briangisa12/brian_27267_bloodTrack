-- =====================================================================
-- Name     : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group    : Wednesday Group C (wed)
-- Project  : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script   : 05_verify.sql - prove every Phase III setting
-- Run as   : brian_admin in the PDB, from the repository root folder
--            sqlplus brian_admin/<your_password>@//localhost:1521/wed_27267_brian_bloodtrack_db @database/setup/05_verify.sql
-- =====================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
COLUMN tablespace_name FORMAT A18
COLUMN file_name       FORMAT A75
COLUMN pdb_name        FORMAT A32
SPOOL screenshots/phase3/05_verify_output.txt

-- Who, where and when
SELECT SYS_CONTEXT('USERENV', 'SESSION_USER') AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME')     AS pdb_name,
       TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS checked_at
FROM   dual;

-- 1. The PDB exists and is open
SELECT name AS pdb_name, open_mode, restricted,
       TO_CHAR(open_time, 'YYYY-MM-DD HH24:MI:SS') AS opened_at
FROM   v$pdbs;

-- 2. Admin user's default and temporary tablespaces, and quotas
SELECT username, default_tablespace, temporary_tablespace, account_status
FROM   dba_users
WHERE  username = 'BRIAN_ADMIN';

SELECT tablespace_name,
       DECODE(max_bytes, -1, 'UNLIMITED', TO_CHAR(max_bytes)) AS quota
FROM   dba_ts_quotas
WHERE  username = 'BRIAN_ADMIN'
ORDER  BY tablespace_name;

-- 3. Each project tablespace: size, autoextend, increment and maximum size
SELECT tablespace_name, file_name,
       bytes / 1024 / 1024                               AS size_mb,
       autoextensible,
       increment_by * (SELECT block_size FROM dba_tablespaces t
                       WHERE t.tablespace_name = f.tablespace_name) / 1024 / 1024 AS next_mb,
       maxbytes / 1024 / 1024                            AS max_mb
FROM   dba_data_files f
WHERE  tablespace_name LIKE 'BLOODTRACK%'
UNION ALL
SELECT tablespace_name, file_name,
       bytes / 1024 / 1024,
       autoextensible,
       increment_by * (SELECT block_size FROM dba_tablespaces t
                       WHERE t.tablespace_name = f.tablespace_name) / 1024 / 1024,
       maxbytes / 1024 / 1024
FROM   dba_temp_files f
WHERE  tablespace_name LIKE 'BLOODTRACK%'
ORDER  BY 1;

SELECT tablespace_name, contents, status
FROM   dba_tablespaces
WHERE  tablespace_name LIKE 'BLOODTRACK%'
ORDER  BY tablespace_name;

-- 4. Archive log mode of the database (a CDB-wide setting)
SELECT name AS cdb_name, log_mode FROM v$database;

COLUMN name FORMAT A60
SELECT sequence#, name, TO_CHAR(completion_time, 'YYYY-MM-DD HH24:MI:SS') AS archived_at
FROM   v$archived_log
ORDER  BY sequence#;

SPOOL OFF
