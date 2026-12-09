-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/packages/1_pkg_blood_unit_management_spec.sql
-- =====================================================================

/*

    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Package      : PKG_BLOOD_UNIT_MANAGEMENT
    Description  : Groups blood-unit expiry management operations.
*/

CREATE OR REPLACE PACKAGE pkg_blood_unit_management
AS

    -- Generates expiry alerts.
    PROCEDURE generate_expiry_alerts (
        p_days_ahead     IN NUMBER,
        p_alerts_created OUT NUMBER
    );

    -- Marks expired available blood units.
    PROCEDURE mark_expired_units (
        p_units_updated OUT NUMBER
    );

END pkg_blood_unit_management;
/

SELECT object_name, status
FROM user_objects
WHERE object_name = 'PKG_BLOOD_UNIT_MANAGEMENT'
  AND object_type = 'PACKAGE';