-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/packages/02_pkg_blood_unit_management_body.sql
-- =====================================================================

/*
    
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Package      : PKG_BLOOD_UNIT_MANAGEMENT
    Description  : Implements blood-unit expiry management operations.
*/

CREATE OR REPLACE PACKAGE BODY pkg_blood_unit_management
AS

    /*
       PRIVATE FUNCTION
       Checks whether the warning period is valid.
       This function cannot be called directly outside the package.
    */
    FUNCTION is_valid_warning_period (
        p_days_ahead IN NUMBER
    )
    RETURN BOOLEAN
    IS
    BEGIN
        RETURN p_days_ahead IS NOT NULL
               AND p_days_ahead >= 0;
    END is_valid_warning_period;


    /*
       PUBLIC PROCEDURE
       Generates expiry alerts using the existing procedure.
    */
    PROCEDURE generate_expiry_alerts (
        p_days_ahead     IN NUMBER,
        p_alerts_created OUT NUMBER
    )
    IS
    BEGIN
        -- Validate using the private function.
        IF NOT is_valid_warning_period(p_days_ahead) THEN
            RAISE_APPLICATION_ERROR(
                -20013,
                'Warning period must be zero or a positive number.'
            );
        END IF;

        -- Call the existing standalone procedure.
        pr_generate_expiry_alerts(
            p_days_ahead,
            p_alerts_created
        );

    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END generate_expiry_alerts;


    /*
       PUBLIC PROCEDURE
       Marks expired available blood units.
    */
    PROCEDURE mark_expired_units (
        p_units_updated OUT NUMBER
    )
    IS
    BEGIN
        -- Call the existing standalone procedure.
        pr_mark_expired_units(p_units_updated);

    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END mark_expired_units;

END pkg_blood_unit_management;
/


SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'PKG_BLOOD_UNIT_MANAGEMENT'
  AND object_type IN ('PACKAGE', 'PACKAGE BODY')
ORDER BY object_type;
