-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/cursors/01_pr_list_available_units_bulk.sql
-- =====================================================================

/*
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

    Procedure    : PR_LIST_AVAILABLE_UNITS_BULK
    Description  : Uses an explicit cursor and BULK COLLECT
                   to retrieve available blood units in batches.
*/

CREATE OR REPLACE PROCEDURE pr_list_available_units_bulk
IS
    -- Collection to store fetched blood-unit records.
    TYPE t_unit_collection IS TABLE OF blood_units.unit_id%TYPE;

    v_unit_ids t_unit_collection;

    -- Explicit cursor.
    CURSOR c_available_units IS
        SELECT unit_id
        FROM blood_units
        WHERE status = 'AVAILABLE'
        ORDER BY unit_id;

    v_total_units NUMBER := 0;

BEGIN
    OPEN c_available_units;

    LOOP
        -- Fetch records in batches of 100.
        FETCH c_available_units
        BULK COLLECT INTO v_unit_ids
        LIMIT 100;

        EXIT WHEN v_unit_ids.COUNT = 0;

        v_total_units := v_total_units + v_unit_ids.COUNT;

        DBMS_OUTPUT.PUT_LINE(
            'Batch retrieved: ' || v_unit_ids.COUNT || ' units.'
        );
    END LOOP;

    CLOSE c_available_units;

    DBMS_OUTPUT.PUT_LINE(
        'Total available units retrieved: ' || v_total_units
    );

EXCEPTION
    WHEN OTHERS THEN
        IF c_available_units%ISOPEN THEN
            CLOSE c_available_units;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20020,
            'Error retrieving available blood units: ' || SQLERRM
        );
END;
/



SELECT object_name, status
FROM user_objects
WHERE object_name = 'PR_LIST_AVAILABLE_UNITS_BULK'
  AND object_type = 'PROCEDURE';
