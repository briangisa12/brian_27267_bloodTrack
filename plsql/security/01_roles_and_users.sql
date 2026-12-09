-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 01_roles_and_users.sql - least-privilege access control
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Who can do what:
--   BRIAN_ADMIN   schema owner / DBA. Owns every object, runs scheduled jobs
--                 and maintenance. Not an employee: not limited by the
--                 weekday rule, but every change is still audited.
--   BRIAN_CLERK   employee (role BLOODTRACK_EMPLOYEE): reads all business
--                 tables, changes operational data, runs the Phase V
--                 procedures. Limited by the weekday/holiday rule.
--                 Cannot see or change AUDIT_LOG, HOLIDAYS or TEST_CLOCK.
--   BRIAN_AUDITOR read-only (role BLOODTRACK_AUDITOR): reads reports and the
--                 audit log through views and the safe search procedure.
--                 Cannot change anything.
-- Passwords follow the lab convention; never use them on a real system.

SET ECHO ON
SET VERIFY OFF
SET LINESIZE 200
SPOOL screenshots/phase6/05_roles_and_users_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- Re-run safety
BEGIN
  FOR u IN (SELECT username FROM all_users WHERE username IN ('BRIAN_CLERK','BRIAN_AUDITOR')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
  FOR r IN (SELECT role FROM dba_roles WHERE role IN ('BLOODTRACK_EMPLOYEE','BLOODTRACK_AUDITOR')) LOOP
    EXECUTE IMMEDIATE 'DROP ROLE ' || r.role;
  END LOOP;
END;
/

CREATE ROLE bloodtrack_employee;
CREATE ROLE bloodtrack_auditor;

-- Employee: read everything it works with, change operational data only
GRANT SELECT ON donation_sites   TO bloodtrack_employee;
GRANT SELECT ON component_types  TO bloodtrack_employee;
GRANT SELECT ON hospitals        TO bloodtrack_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON donors           TO bloodtrack_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON donations        TO bloodtrack_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON blood_units      TO bloodtrack_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON unit_issues      TO bloodtrack_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON donor_recalls    TO bloodtrack_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON expiry_alerts    TO bloodtrack_employee;
GRANT SELECT, INSERT, UPDATE         ON recall_campaigns TO bloodtrack_employee;
GRANT SELECT ON vw_available_units   TO bloodtrack_employee;
GRANT SELECT ON vw_upcoming_holidays TO bloodtrack_employee;
GRANT EXECUTE ON pkg_blood_unit_management TO bloodtrack_employee;
GRANT EXECUTE ON pr_update_recall_outcome  TO bloodtrack_employee;
GRANT EXECUTE ON fn_is_donor_eligible      TO bloodtrack_employee;
GRANT EXECUTE ON fn_available_stock        TO bloodtrack_employee;
-- staff can check whether today is open for changes
GRANT EXECUTE ON fn_restricted_day         TO bloodtrack_employee;
GRANT EXECUTE ON fn_effective_date         TO bloodtrack_employee;

-- Auditor: read-only reports and the audit log
GRANT SELECT ON vw_donation_history  TO bloodtrack_auditor;
GRANT SELECT ON vw_stock_summary     TO bloodtrack_auditor;
GRANT SELECT ON vw_recall_report     TO bloodtrack_auditor;
GRANT SELECT ON vw_upcoming_holidays TO bloodtrack_auditor;
GRANT SELECT ON audit_log            TO bloodtrack_auditor;

CREATE USER brian_clerk IDENTIFIED BY "&&clerk_pwd"
  DEFAULT TABLESPACE bloodtrack_data TEMPORARY TABLESPACE bloodtrack_temp QUOTA 0 ON bloodtrack_data;
CREATE USER brian_auditor IDENTIFIED BY "&&auditor_pwd"
  DEFAULT TABLESPACE bloodtrack_data TEMPORARY TABLESPACE bloodtrack_temp QUOTA 0 ON bloodtrack_data;
GRANT CREATE SESSION, bloodtrack_employee TO brian_clerk;
GRANT CREATE SESSION, bloodtrack_auditor  TO brian_auditor;

COLUMN grantee FORMAT A20
COLUMN table_name FORMAT A28
COLUMN privileges FORMAT A40
SELECT grantee, table_name, LISTAGG(privilege, ', ') WITHIN GROUP (ORDER BY privilege) AS privileges
FROM   user_tab_privs_made
WHERE  grantee IN ('BLOODTRACK_EMPLOYEE','BLOODTRACK_AUDITOR')
GROUP  BY grantee, table_name ORDER BY grantee, table_name;

SELECT grantee, granted_role FROM dba_role_privs
WHERE  grantee IN ('BRIAN_CLERK','BRIAN_AUDITOR') ORDER BY grantee;

SPOOL OFF
