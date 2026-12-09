-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/functions/03_fn_is_donor_eligible.sql
-- =====================================================================

/*
   
    
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Function     : FN_IS_DONOR_ELIGIBLE
    Description  : Checks whether a donor is eligible based on
                   the donor's current status.
*/

CREATE OR REPLACE FUNCTION fn_is_donor_eligible (
    p_donor_id IN donors.donor_id%TYPE
)
RETURN VARCHAR2
IS
    v_donor_status donors.status%TYPE;
    ex_invalid_donor_id EXCEPTION;
BEGIN
    IF p_donor_id IS NULL THEN
        RAISE ex_invalid_donor_id;
    END IF;

    SELECT status
    INTO v_donor_status
    FROM donors
    WHERE donor_id = p_donor_id;

    IF v_donor_status = 'ACTIVE' THEN
        RETURN 'ELIGIBLE';
    ELSE
        RETURN 'NOT ELIGIBLE';
    END IF;

EXCEPTION
    WHEN ex_invalid_donor_id THEN
        RAISE_APPLICATION_ERROR(
            -20007,
            'Donor ID is required.'
        );

    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20008,
            'Donor does not exist.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20009,
            'Error checking donor eligibility: ' || SQLERRM
        );
END fn_is_donor_eligible;
/


SELECT object_name, status
FROM user_objects
WHERE object_name = 'FN_IS_DONOR_ELIGIBLE'
  AND object_type = 'FUNCTION';
