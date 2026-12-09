-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : plsql/analytics/02_site_donation_volume_ranking.sql
-- =====================================================================

/*
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

    Query        : Donation Site Volume Ranking
    Business Question:
    Which donation sites have collected the greatest
    total volume of blood?

    Window Function: RANK()
*/

SELECT
    site_id,
    site_name,
    city,
    site_type,
    total_volume_cc,
    RANK() OVER (
        ORDER BY total_volume_cc DESC
    ) AS site_rank
FROM (
    SELECT
        s.site_id,
        s.site_name,
        s.city,
        s.site_type,
        SUM(d.volume_cc) AS total_volume_cc
    FROM donation_sites s
    JOIN donations d
        ON s.site_id = d.site_id
    GROUP BY
        s.site_id,
        s.site_name,
        s.city,
        s.site_type
)
ORDER BY site_rank, site_name;
