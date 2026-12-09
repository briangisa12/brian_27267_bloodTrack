-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : tests/phase5/procedure2_testsql.sql
-- =====================================================================
SET SERVEROUTPUT ON;

SAVEPOINT before_mark_expired_test;

DECLARE
    v_units_updated NUMBER;
    v_available_before NUMBER;
    v_expired_before NUMBER;
    v_available_during NUMBER;
    v_expired_during NUMBER;
BEGIN
    -- Record the original status counts.
    SELECT COUNT(*) INTO v_available_before
    FROM blood_units
    WHERE status = 'AVAILABLE';

    SELECT COUNT(*) INTO v_expired_before
    FROM blood_units
    WHERE status = 'EXPIRED';

    -- Execute Procedure 2.
    pr_mark_expired_units(v_units_updated);

    -- Check the updated status counts.
    SELECT COUNT(*) INTO v_available_during
    FROM blood_units
    WHERE status = 'AVAILABLE';

    SELECT COUNT(*) INTO v_expired_during
    FROM blood_units
    WHERE status = 'EXPIRED';

    DBMS_OUTPUT.PUT_LINE(
        'Available before: ' || v_available_before
    );

    DBMS_OUTPUT.PUT_LINE(
        'Expired before: ' || v_expired_before
    );

    DBMS_OUTPUT.PUT_LINE(
        'Units updated: ' || v_units_updated
    );

    DBMS_OUTPUT.PUT_LINE(
        'Available during test: ' || v_available_during
    );

    DBMS_OUTPUT.PUT_LINE(
        'Expired during test: ' || v_expired_during
    );
END;
/

-- Restore the original database records.
ROLLBACK TO before_mark_expired_test;

-- Confirm the original status distribution.
SELECT status, COUNT(*) AS total_units
FROM blood_units
GROUP BY status
ORDER BY status;













SET SERVEROUTPUT ON;

SAVEPOINT before_issued_test;

DECLARE
    v_issued_before NUMBER;
    v_issued_after NUMBER;
    v_updated NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_issued_before
    FROM blood_units
    WHERE status = 'ISSUED';

    pr_mark_expired_units(v_updated);

    SELECT COUNT(*)
    INTO v_issued_after
    FROM blood_units
    WHERE status = 'ISSUED';

    DBMS_OUTPUT.PUT_LINE(
        'Issued units before: ' || v_issued_before
    );

    DBMS_OUTPUT.PUT_LINE(
        'Issued units after: ' || v_issued_after
    );

    DBMS_OUTPUT.PUT_LINE(
        'Available units updated: ' || v_updated
    );
END;
/

ROLLBACK TO before_issued_test;





SELECT COUNT(*) AS expired_available_units
FROM blood_units
WHERE status = 'AVAILABLE'
  AND expiry_date < TRUNC(SYSDATE);
  
  
  
  
  
  
  SET SERVEROUTPUT ON;

SAVEPOINT before_final_expiry_check;

DECLARE
    v_updated NUMBER;
    v_remaining NUMBER;
BEGIN
    -- Execute the procedure.
    pr_mark_expired_units(v_updated);

    -- Check whether any expired units remain AVAILABLE.
    SELECT COUNT(*)
    INTO v_remaining
    FROM blood_units
    WHERE status = 'AVAILABLE'
      AND expiry_date < TRUNC(SYSDATE);

    DBMS_OUTPUT.PUT_LINE(
        'Units updated: ' || v_updated
    );

    DBMS_OUTPUT.PUT_LINE(
        'Expired units still AVAILABLE: ' || v_remaining
    );
END;
/

ROLLBACK TO before_final_expiry_check;






SET SERVEROUTPUT ON;

SAVEPOINT before_recall_update_test;

DECLARE
    v_outcome VARCHAR2(12);
    v_contacted_on DATE;
BEGIN
    -- Update recall 52.
    pr_update_recall_outcome(
        p_recall_id => 52,
        p_outcome   => 'NO_ANSWER'
    );

    -- Retrieve the updated record.
    SELECT outcome, contacted_on
    INTO v_outcome, v_contacted_on
    FROM donor_recalls
    WHERE recall_id = 52;

    DBMS_OUTPUT.PUT_LINE(
        'Recall ID: 52'
    );

    DBMS_OUTPUT.PUT_LINE(
        'Updated outcome: ' || v_outcome
    );

    DBMS_OUTPUT.PUT_LINE(
        'Contacted date: ' ||
        TO_CHAR(v_contacted_on, 'DD-MON-YYYY HH24:MI:SS')
    );
END;
/

-- Restore the original record.
ROLLBACK TO before_recall_update_test;





SET SERVEROUTPUT ON;

BEGIN
    pr_update_recall_outcome(
        p_recall_id => 52,
        p_outcome   => 'INVALID'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'Expected error: ' || SQLERRM
        );
END;
/



SET SERVEROUTPUT ON;

BEGIN
    pr_update_recall_outcome(
        p_recall_id => NULL,
        p_outcome   => 'DONATED'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'Expected error: ' || SQLERRM
        );
END;
/





SET SERVEROUTPUT ON;

BEGIN
    pr_update_recall_outcome(
        p_recall_id => NULL,
        p_outcome   => 'DONATED'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Error message: ' || SQLERRM);
END;
/



SET SERVEROUTPUT ON;

BEGIN
    pr_update_recall_outcome(
        p_recall_id => -1,
        p_outcome   => 'DONATED'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/




SET SERVEROUTPUT ON;

BEGIN
    pr_update_recall_outcome(
        p_recall_id => -1,
        p_outcome   => 'DONATED'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

SELECT MAX(recall_id) AS highest_recall_id
FROM donor_recalls;


SET SERVEROUTPUT ON;

BEGIN
    pr_update_recall_outcome(
        p_recall_id => 749,
        p_outcome   => 'DONATED'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/


SELECT
    recall_id,
    outcome,
    contacted_on
FROM donor_recalls
WHERE recall_id = 52;