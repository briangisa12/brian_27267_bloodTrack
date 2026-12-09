-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/analytics/04_monthly_donation_comparison.sql
-- =====================================================================

/*
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

    Query        : Monthly Donation Comparison
    Business Question:
    How does each month's blood donation volume compare
    with the previous month?

    Window Function: LAG()
*/

SELECT
    TO_CHAR(month_date, 'MON-YYYY') AS donation_month,
    monthly_volume_cc,

    LAG(monthly_volume_cc) OVER (
        ORDER BY month_date
    ) AS previous_month_volume_cc,

    monthly_volume_cc -
    LAG(monthly_volume_cc) OVER (
        ORDER BY month_date
    ) AS volume_difference_cc

FROM (
    SELECT
        TRUNC(donation_date, 'MM') AS month_date,
        SUM(volume_cc) AS monthly_volume_cc
    FROM donations
    GROUP BY TRUNC(donation_date, 'MM')
)
ORDER BY month_date;
