-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : tests/phase5/package_test.sql
-- =====================================================================
SET SERVEROUTPUT ON;

DECLARE
    v_alerts_created NUMBER;
BEGIN
    -- Test 1: Negative warning period
    BEGIN
        pkg_blood_unit_management.generate_expiry_alerts(
            -1,
            v_alerts_created
        );
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'Negative input test: ' || SQLERRM
            );
    END;

    -- Test 2: NULL warning period
    BEGIN
        pkg_blood_unit_management.generate_expiry_alerts(
            NULL,
            v_alerts_created
        );
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'NULL input test: ' || SQLERRM
            );
    END;
END;
/


SET SERVEROUTPUT ON;

DECLARE
    v_units_updated NUMBER;
BEGIN
    SAVEPOINT package_expiry_test;

    DBMS_OUTPUT.PUT_LINE('Testing package expired-unit management');

    pkg_blood_unit_management.mark_expired_units(
        v_units_updated
    );

    DBMS_OUTPUT.PUT_LINE(
        'Units updated: ' || v_units_updated
    );

    ROLLBACK TO package_expiry_test;

    DBMS_OUTPUT.PUT_LINE('Transaction rolled back successfully.');
END;
/



SELECT status, COUNT(*) AS total_units
FROM blood_units
GROUP BY status
ORDER BY status;