-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : tests/phase5/function3_valid_test.sql
-- =====================================================================

SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'Donor eligibility: ' ||
        fn_is_donor_eligible(1)
    );
END;
/
SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE(
        fn_is_donor_eligible(NULL)
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE(
        fn_is_donor_eligible(-1)
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/