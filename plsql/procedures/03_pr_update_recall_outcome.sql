
/*
    Student Name : Brian Ganza GISAGARA
    Student ID   : 27267
    Group        : Wednesday Group C
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Procedure    : PR_UPDATE_RECALL_OUTCOME
    Description  : Updates a donor recall outcome and records
                   the date when the donor was contacted.
*/

CREATE OR REPLACE PROCEDURE pr_update_recall_outcome (
    p_recall_id IN donor_recalls.recall_id%TYPE,
    p_outcome   IN donor_recalls.outcome%TYPE
)
IS
    v_recall_count NUMBER;
    ex_invalid_outcome EXCEPTION;
BEGIN
    -- Validate the recall ID.
    IF p_recall_id IS NULL OR p_recall_id <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20016,
            'A valid recall ID is required.'
        );
    END IF;

    -- Validate the outcome.
    IF p_outcome IS NULL
       OR p_outcome NOT IN (
           'PENDING',
           'DONATED',
           'NOT_DONATED',
           'DECLINED',
           'NO_ANSWER'
       )
    THEN
        RAISE ex_invalid_outcome;
    END IF;

    -- Check whether the recall exists.
    SELECT COUNT(*)
    INTO v_recall_count
    FROM donor_recalls
    WHERE recall_id = p_recall_id;

    IF v_recall_count = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20017,
            'Recall record does not exist.'
        );
    END IF;

    -- Update the recall outcome and contact date.
    UPDATE donor_recalls
    SET outcome = p_outcome,
        contacted_on = SYSDATE
    WHERE recall_id = p_recall_id;

EXCEPTION
    WHEN ex_invalid_outcome THEN
        RAISE_APPLICATION_ERROR(
            -20018,
            'Invalid recall outcome.'
        );

    WHEN OTHERS THEN
        IF SQLCODE IN (-20016, -20017, -20018) THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20019,
                'Error updating recall outcome: ' || SQLERRM
            );
        END IF;
END pr_update_recall_outcome;
/



SELECT object_name, status
FROM user_objects
WHERE object_name = 'PR_UPDATE_RECALL_OUTCOME'
  AND object_type = 'PROCEDURE';
  
  
