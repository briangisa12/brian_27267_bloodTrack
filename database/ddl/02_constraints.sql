-- =====================================================================
-- Name      : Brian Ganza GISAGARA
-- Student ID: 27267
-- Group     : Wednesday Group C (wed)
-- Project   : Blood Donor Recall and Unit Expiry Tracker (bloodtrack)
-- Script    : 02_constraints.sql - PRIMARY KEY, UNIQUE, CHECK and FOREIGN KEY
-- Run as    : brian_admin in wed_27267_brian_bloodtrack_db, from the repo root
-- =====================================================================
-- Naming: pk_<table>, fk_<child>_<parent>, uq_<table>_<column>, ck_<table>_<column>.
-- PK and UNIQUE indexes go to the Phase III index tablespace.
-- All constraints are created ENABLE VALIDATE (Oracle's default, written out).

SET ECHO ON
SET LINESIZE 200
SPOOL screenshots/phase4/02_constraints_output.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS run_by,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS run_at FROM dual;

-- ---------- PRIMARY KEYS ----------
ALTER TABLE donation_sites   ADD CONSTRAINT pk_donation_sites   PRIMARY KEY (site_id)        USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE component_types  ADD CONSTRAINT pk_component_types  PRIMARY KEY (component_code) USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE hospitals        ADD CONSTRAINT pk_hospitals        PRIMARY KEY (hospital_id)    USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE donors           ADD CONSTRAINT pk_donors           PRIMARY KEY (donor_id)       USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE recall_campaigns ADD CONSTRAINT pk_recall_campaigns PRIMARY KEY (campaign_id)    USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE holidays         ADD CONSTRAINT pk_holidays         PRIMARY KEY (holiday_date)   USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE audit_log        ADD CONSTRAINT pk_audit_log        PRIMARY KEY (audit_id)       USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE donations        ADD CONSTRAINT pk_donations        PRIMARY KEY (donation_id)    USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE blood_units      ADD CONSTRAINT pk_blood_units      PRIMARY KEY (unit_id)        USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE unit_issues      ADD CONSTRAINT pk_unit_issues      PRIMARY KEY (issue_id)       USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE donor_recalls    ADD CONSTRAINT pk_donor_recalls    PRIMARY KEY (recall_id)      USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;
ALTER TABLE expiry_alerts    ADD CONSTRAINT pk_expiry_alerts    PRIMARY KEY (alert_id)       USING INDEX TABLESPACE bloodtrack_idx ENABLE VALIDATE;

-- ---------- UNIQUE ----------
ALTER TABLE donation_sites   ADD CONSTRAINT uq_donation_sites_site_name        UNIQUE (site_name)                   USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE component_types  ADD CONSTRAINT uq_component_types_component_name  UNIQUE (component_name)              USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE hospitals        ADD CONSTRAINT uq_hospitals_hospital_name         UNIQUE (hospital_name)               USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE donors           ADD CONSTRAINT uq_donors_source_row_no            UNIQUE (source_row_no)               USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE recall_campaigns ADD CONSTRAINT uq_recall_campaigns_campaign_name  UNIQUE (campaign_name)               USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE donations        ADD CONSTRAINT uq_donations_donor_date            UNIQUE (donor_id, donation_date)     USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE blood_units      ADD CONSTRAINT uq_blood_units_donation_component  UNIQUE (donation_id, component_code) USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE unit_issues      ADD CONSTRAINT uq_unit_issues_unit_id             UNIQUE (unit_id)                     USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE donor_recalls    ADD CONSTRAINT uq_donor_recalls_donor_campaign    UNIQUE (donor_id, campaign_id)       USING INDEX TABLESPACE bloodtrack_idx;
ALTER TABLE expiry_alerts    ADD CONSTRAINT uq_expiry_alerts_unit_date         UNIQUE (unit_id, alert_date)         USING INDEX TABLESPACE bloodtrack_idx;

-- ---------- CHECK ----------
ALTER TABLE donation_sites   ADD CONSTRAINT ck_donation_sites_site_type      CHECK (site_type IN ('CENTRE','MOBILE'));
ALTER TABLE component_types  ADD CONSTRAINT ck_component_types_code          CHECK (component_code = UPPER(component_code));
ALTER TABLE component_types  ADD CONSTRAINT ck_component_types_shelf_life    CHECK (shelf_life_days BETWEEN 1 AND 3650);
ALTER TABLE donors           ADD CONSTRAINT ck_donors_status                 CHECK (status IN ('ACTIVE','DEFERRED'));
ALTER TABLE donors           ADD CONSTRAINT ck_donors_source_row_no          CHECK (source_row_no > 0);
ALTER TABLE donors           ADD CONSTRAINT ck_donors_deferred_until         CHECK ((status = 'ACTIVE'   AND deferred_until IS NULL)
                                                                                 OR (status = 'DEFERRED' AND deferred_until IS NOT NULL));
ALTER TABLE recall_campaigns ADD CONSTRAINT ck_recall_campaigns_type         CHECK (campaign_type IN ('ROUTINE','URGENT'));
ALTER TABLE holidays         ADD CONSTRAINT ck_holidays_holiday_date         CHECK (holiday_date = TRUNC(holiday_date));
ALTER TABLE audit_log        ADD CONSTRAINT ck_audit_log_operation           CHECK (operation IN ('INSERT','UPDATE','DELETE'));
ALTER TABLE audit_log        ADD CONSTRAINT ck_audit_log_outcome             CHECK (outcome IN ('ALLOWED','DENIED'));
ALTER TABLE donations        ADD CONSTRAINT ck_donations_volume_cc           CHECK (volume_cc BETWEEN 200 AND 500);
ALTER TABLE donations        ADD CONSTRAINT ck_donations_is_date_estimated   CHECK (is_date_estimated IN ('Y','N'));
ALTER TABLE donations        ADD CONSTRAINT ck_donations_screening_result    CHECK (screening_result IN ('PENDING','PASSED','FAILED'));
ALTER TABLE donations        ADD CONSTRAINT ck_donations_donation_date       CHECK (donation_date = TRUNC(donation_date));
ALTER TABLE blood_units      ADD CONSTRAINT ck_blood_units_status            CHECK (status IN ('AVAILABLE','ISSUED','EXPIRED','DISCARDED'));
ALTER TABLE donor_recalls    ADD CONSTRAINT ck_donor_recalls_outcome         CHECK (outcome IN ('PENDING','DONATED','NOT_DONATED','DECLINED','NO_ANSWER'));
ALTER TABLE donor_recalls    ADD CONSTRAINT ck_donor_recalls_return_score    CHECK (return_score BETWEEN 0 AND 100);
ALTER TABLE expiry_alerts    ADD CONSTRAINT ck_expiry_alerts_status          CHECK (status IN ('OPEN','HANDLED'));

-- ---------- FOREIGN KEYS (delete rule in brackets, see data_dictionary.md) ----------
-- [NO ACTION] donation history must never be lost
ALTER TABLE donations ADD CONSTRAINT fk_donations_donors
  FOREIGN KEY (donor_id) REFERENCES donors (donor_id);
-- [NO ACTION] a site with recorded donations cannot be removed
ALTER TABLE donations ADD CONSTRAINT fk_donations_donation_sites
  FOREIGN KEY (site_id) REFERENCES donation_sites (site_id);
-- [CASCADE] a unit cannot exist without the donation it was made from
ALTER TABLE blood_units ADD CONSTRAINT fk_blood_units_donations
  FOREIGN KEY (donation_id) REFERENCES donations (donation_id) ON DELETE CASCADE;
-- [NO ACTION] a component type in use cannot be removed
ALTER TABLE blood_units ADD CONSTRAINT fk_blood_units_component_types
  FOREIGN KEY (component_code) REFERENCES component_types (component_code);
-- [NO ACTION] an issued unit is traceability evidence and must stay
ALTER TABLE unit_issues ADD CONSTRAINT fk_unit_issues_blood_units
  FOREIGN KEY (unit_id) REFERENCES blood_units (unit_id);
-- [NO ACTION] issue history must stay when a hospital is deactivated
ALTER TABLE unit_issues ADD CONSTRAINT fk_unit_issues_hospitals
  FOREIGN KEY (hospital_id) REFERENCES hospitals (hospital_id);
-- [CASCADE] an alert means nothing without its unit
ALTER TABLE expiry_alerts ADD CONSTRAINT fk_expiry_alerts_blood_units
  FOREIGN KEY (unit_id) REFERENCES blood_units (unit_id) ON DELETE CASCADE;
-- [CASCADE] recall entries belong to the donor
ALTER TABLE donor_recalls ADD CONSTRAINT fk_donor_recalls_donors
  FOREIGN KEY (donor_id) REFERENCES donors (donor_id) ON DELETE CASCADE;
-- [CASCADE] cancelling a campaign removes its call list
ALTER TABLE donor_recalls ADD CONSTRAINT fk_donor_recalls_recall_campaigns
  FOREIGN KEY (campaign_id) REFERENCES recall_campaigns (campaign_id) ON DELETE CASCADE;
-- [SET NULL] the campaign stays on record if its target component is retired
ALTER TABLE recall_campaigns ADD CONSTRAINT fk_recall_campaigns_component_types
  FOREIGN KEY (component_code) REFERENCES component_types (component_code) ON DELETE SET NULL;

SELECT constraint_type, COUNT(*) AS constraints
FROM   user_constraints
WHERE  table_name IN (SELECT table_name FROM user_tables)
GROUP  BY constraint_type ORDER BY constraint_type;

SPOOL OFF
