-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/analytics/01_donor_donation_ranking.sql
-- =====================================================================

/*
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

    Query        : Donor Donation Ranking
    Business Question:
    Which donors have made the highest number of blood donations?

    Window Function: ROW_NUMBER()
*/

SELECT
    donor_id,
    total_donations,
    latest_donation_date,
    ROW_NUMBER() OVER (
        ORDER BY total_donations DESC,
                 latest_donation_date DESC,
                 donor_id
    ) AS donor_rank
FROM (
    SELECT
        donor_id,
        COUNT(donation_id) AS total_donations,
        MAX(donation_date) AS latest_donation_date
    FROM donations
    GROUP BY donor_id
)
ORDER BY donor_rank;



SELECT column_name, data_type
FROM user_tab_columns
WHERE table_name = 'DONATION_SITES'
ORDER BY column_id;
