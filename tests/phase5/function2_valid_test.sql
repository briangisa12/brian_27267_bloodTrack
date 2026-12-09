-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : tests/phase5/function2_valid_test.sql
-- =====================================================================
SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'RBC expiry date: ' ||
        TO_CHAR(
            fn_calculate_expiry_date(
                DATE '2026-01-01',
                'RBC'
            ),
            'DD-MON-YYYY'
        )
    );
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE(
        TO_CHAR(
            fn_calculate_expiry_date(
                DATE '2026-01-01',
                'XYZ'
            ),
            'DD-MON-YYYY'
        )
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error received: ' || SQLERRM);
END;
/