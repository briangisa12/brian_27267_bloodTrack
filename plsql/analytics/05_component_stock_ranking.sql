-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/analytics/05_component_stock_ranking.sql
-- =====================================================================

/*

    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

    Query        : Blood Component Expiry Ranking
    Business Question:
    Which blood components have the greatest number
    of expired blood units?

    Window Function: DENSE_RANK()
*/

SELECT
    component_code,
    total_expired_units,
    DENSE_RANK() OVER (
        ORDER BY total_expired_units DESC
    ) AS expiry_rank
FROM (
    SELECT
        component_code,
        COUNT(unit_id) AS total_expired_units
    FROM blood_units
    WHERE status = 'AVAILABLE'
      AND expiry_date < TRUNC(SYSDATE)
    GROUP BY component_code
)
ORDER BY expiry_rank, component_code;
