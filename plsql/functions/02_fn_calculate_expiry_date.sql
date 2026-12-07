
/*
    Student Name : Brian Ganza GISAGARA
    Student ID   : 27267
    Group        : Wednesday Group C
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Function     : FN_CALCULATE_EXPIRY_DATE
    Description  : Calculates a blood component's expiry date
                   using its donation date and shelf life.
*/

CREATE OR REPLACE FUNCTION fn_calculate_expiry_date (
    p_donation_date IN donations.donation_date%TYPE,
    p_component_code IN component_types.component_code%TYPE
)
RETURN DATE
IS
    v_shelf_life component_types.shelf_life_days%TYPE;

    ex_invalid_input EXCEPTION;
BEGIN
    -- Validate the input values.
    IF p_donation_date IS NULL
       OR TRIM(p_component_code) IS NULL THEN
        RAISE ex_invalid_input;
    END IF;

    -- Retrieve the shelf life for the selected component.
    SELECT shelf_life_days
    INTO v_shelf_life
    FROM component_types
    WHERE component_code = UPPER(TRIM(p_component_code));

    -- Calculate and return the expiry date.
    RETURN p_donation_date + v_shelf_life;

EXCEPTION
    WHEN ex_invalid_input THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Donation date and component code are required.'
        );

    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'Invalid component code. Component does not exist.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Error calculating expiry date: ' || SQLERRM
        );
END fn_calculate_expiry_date;
/

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'FN_CALCULATE_EXPIRY_DATE';
