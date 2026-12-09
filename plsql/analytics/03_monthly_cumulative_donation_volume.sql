-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/analytics/03_monthly_cumulative_donation_volume.sql
-- =====================================================================

/*
  
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

    Query        : Monthly Cumulative Donation Volume
    Business Question:
    How much blood is collected each month, and how does
    the cumulative total grow over time?

    Window Function: SUM() OVER()
*/

SELECT
    TO_CHAR(month_date, 'MON-YYYY') AS donation_month,
    monthly_volume_cc,
    SUM(monthly_volume_cc) OVER (
        ORDER BY month_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_volume_cc
FROM (
    SELECT
        TRUNC(donation_date, 'MM') AS month_date,
        SUM(volume_cc) AS monthly_volume_cc
    FROM donations
    GROUP BY TRUNC(donation_date, 'MM')
)
ORDER BY month_date;

