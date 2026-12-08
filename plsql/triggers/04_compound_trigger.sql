-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 04_compound_trigger.sql - compound trigger on BLOOD_UNITS
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Why a compound trigger here: BLOOD_UNITS needs three things at three
-- timing points that must share state:
--   BEFORE STATEMENT : check the weekday/holiday rule ONCE per statement
--   BEFORE EACH ROW  : block issuing a unit whose expiry date has passed
--                      (the business rule promised in Phase 0)
--   AFTER EACH ROW   : remember which units were changed
--   AFTER STATEMENT  : write ONE audit row with the row count and unit ids
-- Bulk statements (e.g. pr_mark_expired_units updating hundreds of units)
-- therefore give one audit row, not hundreds, and the shared variables are
-- reset automatically for every statement.

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase6/04_compound_trigger_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

CREATE OR REPLACE TRIGGER trg_blood_units_compound
FOR INSERT OR UPDATE OR DELETE ON blood_units
COMPOUND TRIGGER

  v_operation VARCHAR2(10);
  v_rows      PLS_INTEGER := 0;
  v_ids       VARCHAR2(4000);
  v_today     DATE;

  BEFORE STATEMENT IS
  BEGIN
    v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    v_today     := TRUNC(fn_effective_date);
    -- weekday / holiday rule, checked once; ALLOWED is logged after the statement
    pr_check_dml_rule('BLOOD_UNITS', v_operation, p_log_allowed => FALSE);
  END BEFORE STATEMENT;

  BEFORE EACH ROW IS
  BEGIN
    IF UPDATING AND :NEW.status = 'ISSUED' AND :OLD.status <> 'ISSUED'
       AND :NEW.expiry_date < v_today THEN
      pr_log_audit('BLOOD_UNITS', 'UPDATE', 'DENIED',
                   'Issue blocked: unit ' || :NEW.unit_id || ' expired on '
                   || TO_CHAR(:NEW.expiry_date, 'YYYY-MM-DD'), TO_CHAR(:NEW.unit_id));
      RAISE_APPLICATION_ERROR(-20102,
        'UNIT EXPIRED: blood unit ' || :NEW.unit_id || ' expired on '
        || TO_CHAR(:NEW.expiry_date, 'YYYY-MM-DD') || ' and cannot be issued.');
    END IF;
  END BEFORE EACH ROW;

  AFTER EACH ROW IS
  BEGIN
    v_rows := v_rows + 1;
    IF v_rows <= 10 THEN
      v_ids := v_ids || CASE WHEN v_ids IS NOT NULL THEN ',' END
               || TO_CHAR(CASE WHEN DELETING THEN :OLD.unit_id ELSE :NEW.unit_id END);
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    pr_log_audit('BLOOD_UNITS', v_operation, 'ALLOWED',
                 v_rows || ' row(s) changed on ' || TO_CHAR(v_today, 'YYYY-MM-DD DY', 'NLS_DATE_LANGUAGE=ENGLISH')
                 || CASE WHEN SYS_CONTEXT('USERENV','SESSION_USER') = $$PLSQL_UNIT_OWNER
                         THEN ' by the schema owner (not restricted)' END
                 || CASE WHEN v_rows > 10 THEN '; first 10 unit ids listed' END,
                 v_ids);
  END AFTER STATEMENT;

END trg_blood_units_compound;
/
SHOW ERRORS

SELECT trigger_name, table_name, trigger_type, triggering_event, status
FROM   user_triggers WHERE table_name = 'BLOOD_UNITS';

SPOOL OFF
