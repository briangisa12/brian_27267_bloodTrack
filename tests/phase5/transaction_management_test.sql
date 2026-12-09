-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : tests/phase5/transaction_management_test.sql
-- =====================================================================

/*
    Project      : Blood Donor Recall and Unit Expiry Tracker (BloodTrack)

    Test         : Transaction Management
    Description  : Demonstrates COMMIT, SAVEPOINT and ROLLBACK.
*/

SET SERVEROUTPUT ON;

-- Display the original record
SELECT recall_id, outcome, contacted_on
FROM donor_recalls
WHERE recall_id = 52;

-- PART 1: Demonstrate SAVEPOINT and ROLLBACK

UPDATE donor_recalls
SET outcome = 'NO_ANSWER'
WHERE recall_id = 52;

SAVEPOINT before_second_update;

UPDATE donor_recalls
SET outcome = 'DECLINED'
WHERE recall_id = 52;

-- Display the temporary change
SELECT recall_id, outcome
FROM donor_recalls
WHERE recall_id = 52;

-- Roll back only the second update
ROLLBACK TO before_second_update;

-- Verify the first update remains
SELECT recall_id, outcome
FROM donor_recalls
WHERE recall_id = 52;

-- Roll back the entire transaction
ROLLBACK;

-- Verify the original record is restored
SELECT recall_id, outcome, contacted_on
FROM donor_recalls
WHERE recall_id = 52;

-- PART 2: Demonstrate COMMIT

UPDATE donor_recalls
SET outcome = 'NO_ANSWER'
WHERE recall_id = 52;

COMMIT;

-- Verify the committed change
SELECT recall_id, outcome, contacted_on
FROM donor_recalls
WHERE recall_id = 52;

-- Restore the original test record
UPDATE donor_recalls
SET outcome = 'DONATED',
    contacted_on = NULL
WHERE recall_id = 52;

COMMIT;

-- Final verification
SELECT recall_id, outcome, contacted_on
FROM donor_recalls
WHERE recall_id = 52;
