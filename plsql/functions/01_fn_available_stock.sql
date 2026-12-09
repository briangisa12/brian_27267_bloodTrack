-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/functions/01_fn_available_stock.sql
-- =====================================================================


-- Project    : Blood Donor Recall and Unit Expiry Tracker
-- Script     : 01_fn_available_stock.sql
-- Purpose    : Calculate available, unexpired blood units


CREATE OR REPLACE FUNCTION fn_available_stock (
    p_component_code IN component_types.component_code%TYPE
)
RETURN NUMBER
IS
    v_component_code component_types.component_code%TYPE;
    v_stock_count    NUMBER;

    ex_invalid_component EXCEPTION;

BEGIN
    -- Validate the input
    IF p_component_code IS NULL THEN
        RAISE ex_invalid_component;
    END IF;

    -- Confirm that the component exists
    SELECT component_code
    INTO v_component_code
    FROM component_types
    WHERE component_code = UPPER(TRIM(p_component_code));

    -- Count available and unexpired units
    SELECT COUNT(*)
    INTO v_stock_count
    FROM blood_units
    WHERE component_code = v_component_code
      AND status = 'AVAILABLE'
      AND expiry_date >= TRUNC(SYSDATE);

    RETURN v_stock_count;

EXCEPTION
    WHEN ex_invalid_component THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Component code cannot be empty.'
        );

    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Invalid component code. Component does not exist.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Error calculating available stock: ' || SQLERRM
        );

END fn_available_stock;
/


SELECT
    object_name,
    object_type,
    status
FROM user_objects
WHERE object_name = 'FN_AVAILABLE_STOCK';
