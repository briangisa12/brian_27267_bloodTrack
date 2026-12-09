-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/functions/04_fn_donor_return_score.sql
-- =====================================================================

/*
    
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Function     : FN_DONOR_RETURN_SCORE
    Description  : Calculates a donor's recall return score
                   based on the recorded recall outcome.
*/

CREATE OR REPLACE FUNCTION fn_donor_return_score (
    p_recall_id IN donor_recalls.recall_id%TYPE
)
RETURN NUMBER
IS
    v_outcome donor_recalls.outcome%TYPE;
    v_return_score NUMBER;
    ex_invalid_recall_id EXCEPTION;
BEGIN
    IF p_recall_id IS NULL THEN
        RAISE ex_invalid_recall_id;
    END IF;

    SELECT outcome
    INTO v_outcome
    FROM donor_recalls
    WHERE recall_id = p_recall_id;

    IF v_outcome = 'DONATED' THEN
        v_return_score := 100;
    ELSE
        v_return_score := 0;
    END IF;

    RETURN v_return_score;

EXCEPTION
    WHEN ex_invalid_recall_id THEN
        RAISE_APPLICATION_ERROR(
            -20010,
            'Recall ID is required.'
        );

    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20011,
            'Recall record does not exist.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'Error calculating donor return score: ' || SQLERRM
        );
END fn_donor_return_score;
/

SELECT object_name, status
FROM user_objects
WHERE object_name = 'FN_DONOR_RETURN_SCORE'
  AND object_type = 'FUNCTION';
  

