
/*
    Student Name : Brian Ganza GISAGARA
    Student ID   : 27267
    Group        : Wednesday Group C
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)
    Procedure    : PR_GENERATE_EXPIRY_ALERTS
    Description  : Generates alerts for available blood units
                   that are expired or approaching expiry.
*/

CREATE OR REPLACE PROCEDURE pr_generate_expiry_alerts (
    p_days_ahead     IN NUMBER,
    p_alerts_created OUT NUMBER
)
IS
    ex_invalid_days EXCEPTION;
BEGIN
    -- Validate the warning period.
    IF p_days_ahead IS NULL OR p_days_ahead < 0 THEN
        RAISE ex_invalid_days;
    END IF;

    -- Generate alerts without creating duplicates.
    INSERT INTO expiry_alerts (
        unit_id,
        alert_date,
        status
    )
    SELECT
        bu.unit_id,
        bu.expiry_date,
        'OPEN'
    FROM blood_units bu
    WHERE bu.status = 'AVAILABLE'
      AND bu.expiry_date <= TRUNC(SYSDATE) + p_days_ahead
      AND NOT EXISTS (
          SELECT 1
          FROM expiry_alerts ea
          WHERE ea.unit_id = bu.unit_id
            AND ea.alert_date = bu.expiry_date
      );

    -- Return the number of alerts generated.
    p_alerts_created := SQL%ROWCOUNT;

EXCEPTION
    WHEN ex_invalid_days THEN
        RAISE_APPLICATION_ERROR(
            -20013,
            'Warning period must be zero or a positive number.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20014,
            'Error generating expiry alerts: ' || SQLERRM
        );
END pr_generate_expiry_alerts;
/


SELECT object_name, status
FROM user_objects
WHERE object_name = 'PR_GENERATE_EXPIRY_ALERTS'
  AND object_type = 'PROCEDURE';
  
  
  
