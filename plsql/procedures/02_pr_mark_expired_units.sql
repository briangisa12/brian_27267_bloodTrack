-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/procedures/02_pr_mark_expired_units.sql
-- =====================================================================

/*
  
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Procedure    : PR_MARK_EXPIRED_UNITS
    Description  : Marks available blood units as expired
                   when their expiry date has passed.
*/

CREATE OR REPLACE PROCEDURE pr_mark_expired_units (
    p_units_updated OUT NUMBER
)
IS
BEGIN
    -- Mark expired available units.
    UPDATE blood_units
    SET status = 'EXPIRED'
    WHERE status = 'AVAILABLE'
      AND expiry_date < TRUNC(SYSDATE);

    -- Return the number of updated units.
    p_units_updated := SQL%ROWCOUNT;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20015,
            'Error marking expired blood units: ' || SQLERRM
        );
END pr_mark_expired_units;
/


SELECT object_name, status
FROM user_objects
WHERE object_name = 'PR_MARK_EXPIRED_UNITS'
  AND object_type = 'PROCEDURE';
  
  
  
