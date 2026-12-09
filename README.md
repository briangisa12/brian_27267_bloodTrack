# Blood Donor Recall and Unit Expiry Tracker

An Oracle PL/SQL database that calls back eligible blood donors and stops blood units from expiring unused. It is built on real donor data and runs every night on its own.

| | |
|---|---|
| **Student** | Brian Ganza GISAGARA |
| **Student ID** | 27267 |
| **Group** | Wednesday Group C |
| **Course** | INSY 8311 – Database Development with PL/SQL · Instructor: Eric Maniraguha · 2026–2027, Semester I |
| **PDB** | `wed_27267_brian_bloodtrack_db` (Oracle AI Database 26ai Free 23.26) |
| **Admin user** | `brian_admin` |

---

## 1. Problem and objectives

**Problem.** Blood banks face two problems at once:
- **Waste.** Red cells keep about 42 days and platelets about 5, so units that are not issued in time expire on the shelf.
- **Shortage.** Stock still runs short, because nobody knows which past donors are eligible to give again and are likely to come back.

With paper records or separate spreadsheets, nobody sees which units are about to expire or which donors to call. Patients who need a transfusion are affected most, and so are blood banks in countries where few people donate. The World Health Organization (2026) reports a median of 4.5 donations per 1,000 people in low-income countries, against 28.9 in high-income countries.

**Main objective:** an Oracle database with PL/SQL that reduces blood unit waste and improves donor return by tracking donors, donations and units in one place.

**Specific objectives**
1. Store donors, donations, components and units in 3NF tables loaded from a real dataset.
2. Find donors who are eligible again (56 days since their last donation) and rank them by how likely they are to return.
3. Enforce stock rules in PL/SQL: an expired unit can never be issued, and the unit that expires first is used first.
4. Flag units expiring within 3 days, block employee changes on weekdays and holidays, and audit every attempt.

## 2. Data source

- **Dataset:** *Blood Transfusion Service Center*, UCI Machine Learning Repository: https://archive.ics.uci.edu/dataset/176/blood+transfusion+service+center (https://doi.org/10.24432/C5GS39)
- **Licence:** CC BY 4.0 · **Size:** 748 donors × 5 fields, no missing values, no personal data
- **Raw file:** [data/raw/](data/raw/), byte-for-byte as downloaded · **Dataset card and quality report:** [data/dataset_card.md](data/dataset_card.md)

## 3. Business process (Phase I)

The modelled process is donor recall, blood collection, stocking and issue of blood units. It has 8 swimlanes, 5 decisions, and every create, retrieve, update and delete/archive activity is marked.

- **Modeling tool:** draw.io (diagrams.net)
- **Published diagram:** [open the published diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=business_process_diagram.io&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Business%20process%22%20id%3D%22KwGAdX82bBuHPjgOklQg%22%3E7V3Zcts4Fv0aVbkfeoq7qEdtSXvKHaesuGf6KQWRkIQJRahJyrLz9Y2NFEXCbkRFcInHqdgUuArnrgfA5cie758%2FJuCw%2Bx2HMBpZRvg8shcjy7It3yd%2FaMuLaDFMh7dsExTyNvPcsELfoWg0ROsRhTC9ODDDOMrQ4bIxwHEMg%2ByiDSQJPl0etsHR5V0PYAtrDasARPXW%2F6Aw2%2FFW3zXO7b9BtN3ldzYNsWcP8oNFQ7oDIT6VmuzlyJ4nGGd8a%2F88hxHtvbxf%2BHkfXtlbPFgC40zlhNu%2FsLP%2Ffvrfx9n83nx8%2FP4FBMmvkquIpjR7yfsgg89k32yX7SPSYJLNDY4zgRW5q%2FgsTqD7QYS2MdmO4Iae%2BQSTDJE%2BnYrmPQpDeuyM3%2BoJREdxq1mEcUiaFjjGCfn7AMlp9FuAmDY%2Fxigjf5bPB5S8kI0vCQi%2BQXrgaGmNfGM0scn27JiiGKYp%2FWIJDuiWPaVCKC6aiIvOmdxEEZEbhGP%2BOc1w8A3F2%2BKWKE3Jw1kG3pBfa%2FF4R%2FIcqXh48t3gc6nrRO9%2FhHgPM%2FaUu5KAOEIaTmdhMr1cZoSS%2FOqJz0AI77a41hlfsiEg%2FgG4LRW40xPaRyCm%2BOxwgr4TbAEFngKdZiDJkXcMiVCUhKAkJKZNP6MomuOIQEBvY2%2BCjbdx6TXF%2FT5U9rMfds8Ef4OlPZOJYZimTHzuiTxEFK30Jc3gnmzcLGa%2Fr76u5r8tF493ywcqKdaMGpEEbbcwSX%2B5CkXTr8NomxNXE2x2Hba34C1hSS5OLCW8BAqkB24qN%2BgZhnVkQhf6oSPred9a255X7MktIumuWQTWMPqMU8R0yV4E5FGJZp6V%2F65ywBpnGd6XjEXtjNxcZPhQESdDBv4nik9EocrQnhmFG6JY9tQwrgNZoqp5U34R81JxbV1661wtAAk%2BxiEFmSF%2F2qEMrg4goHtPxGW%2FataZflXlAkB%2FE8jkwgt8uN7IQBlZXkRdwJpsbOnGyJ09jNxF3k6647zLMj4gZnSZpab2GxIRQGum0mALUExBdT2uwiF4oeor7HSA94djBpl5z44JPTINcAKLB0jOt%2BEtKG9Y3H%2B6f1hx%2B0%2B2p19u7z%2BtSg%2BIzmdeIUaeU7f4FTmyLPdCjixdcuT2Q47%2B2b4oydH8dTmaJxBwYQDxNxiWnL4RoTRTFYqvD8v59O6uVWGwJ0Y7wuD1QxhaMyoiaDMgjR55iHdC2Y4ZFVvYEwXBmN3d3y%2B%2BPn66%2FdKqWLhuSzZi3A%2BxaNFGwDydIFlfkqnIwPK%2Fn28f%2Fvw6JRFlu1IwtloyDn67IefGD2AgtQJFsH8Zcjq9CDn%2FjYlAGRsUo3RHvYyWKHNiX2q%2BtihzUse8u%2BzQpf%2FeyA4B%2Ffdj2WFBJuDNBgU0Q2g89XupHNQ4RqZRB%2BktMIfrteccqyIVoAyNke1gPZajcfuOIATphzzqJ1qZ9DvQa82jmxKWrwOZ2WygJ7fx4XiyNqQGViYzj6%2FLDNFwnNBYDx8zkhBCwfvBIEIxywJoR1pGjFnamJ6oDeivgLTm7E0JL6goIO%2FJ2xf%2BI4hwOnx3b0poxZ%2BKDRaDCLqcvK2NpjdV%2Bb4cwrLF3uH9%2Bpj%2BmLU2ZNZ6Y71irb2150oTsOk2gZD66gxzz03zK%2FvDVRCMvbp9tKv28RKQiaMLD1XeTIZHox70NSXw2I8MkznpgwISHj4xYNiIl0GMJdTlvny%2FEhQb2vRFQmX9VJnLvDRKacTHJL0ONCWz5jraYFKllnI8h5u8PMAtSU3YINQTStmgtRim2MHg2%2Bg8Fr0jh2Hat%2F0fpajqs75wVJV8kslJh%2B5vmQ9WUZfHx6kEqcwyVAgi0rVCBK4bklRwiqZRSStNbV5Rwhd1oc5t5pUh3MAkAREjIUBK7bGy4ranqUQGLjNHfa7XUuWjJELwnnLHfEITFyBtyaNpeRXtN7Uhr8oq6fbmLYwU8fBrdJ4Axp15kpuFalytYhPad%2BCmZbbkwS0JofRTUQvEXlDYYbCLUYBArC8cH%2BsDSXlamTX0cPwLHxrgWptC8o35yC%2BKWVpM5w7hmHSCythvN6pr%2By1xwZbyXDOJVHQYfK%2BCBMKYT%2Bs4gJTys%2FqYJ9OtBli6gmxLecqWXiV9Pexa%2B67jKgfZi9eVdIHSAEjdqXEDkmCHniDvYXLo7Wo%2BfVgsF7%2F0d8KOSbqlrSBceSpXXUjeVRDOJUxf9D32KmZBX%2FStPE1Ls%2FNucZ5WZfUFm71H%2FhTTt0J%2B2CbBdOZ%2FuoMRXbMRoY3KJOCurMTYbMuxS1i1n4okv42fyBdjZKr%2BGT4TfcZclVbLAR0urbbK%2BFQdodB8%2FRXIjlS5p39Mb%2B%2Bms7tlj3XXH7eUT9uqLJtEJt6Tg79lY5p0CZ8mD28Zldn52mZn2Kr0mmYz0Mpg2ROCp7InFxOx2d49ZnF%2FDEHya3FAHgKURrWJ249V5vt1Nne7RVbelvBvnfgQ%2FVnjAxQCwmQDluPDatbIkO93zlhlaDWKiDL7975dykqkEWzUVl%2Fm6NhtZY62MsE3eMciFn5x%2F0Aug3LrwBpBVlgNah3EfHHj5sPyw32PbQSJQdqKOpW5R4mkdEgF%2F3GJNHgCiNgRMS9DDyFs2eOWZl3YylyfZvXVT%2FzcitIbAscbUbNhxJig4FuxlvPs9FXUlirs19vV6nFJ1FZUg3gk%2F7tSZ9duS52VKcPBS04xXyfd4SSjJX7ywT%2BQ0tl3GzYX45hsaUec1xP1dykIsS%2Bt5Q7KSz%2Ffe2BYiFYCD2RbW3BoudWZ1PqCw16tAdUwceMB%2FnWEacbHiXc4PaCMzea7gc9EGmIQ6SgIVOistmWhjipBmAP8TmsEfQYZ4jY%2FhjBMR8Wgkp6sbmK1tJbLUWULJfh3vUJlBcVkOqaZVBeL%2BTh8TOCvI4gzlL1cp5oq3tVwLr2rthjMUSXmeogTCaogZ9PyxIpn1wmI083xyiUpKuiMjbbQUeXEmrKiAw19HgpVJf2uK%2BiZmG3ZTgkh9lMNjOdFNdcgpsnPHsRgq7X6haVtZayjSknloL7TOGdJzqPY7XHC50Tq0VGnUqFAn46qsl4S3AdGWhejoTyr5CUsioonorBFWqpWyzdrw18%2FSmbMqxwYbZg%2BLm6%2FfL27%2F%2FhzUmKOKiUmE6suJztz3GkpbPI7omWl9VHbY6MlattRZZ40K%2Fk1wfHniC4CMcDoYt5yAPYHQA23Lk3xvbY0RXVWWlOOd6Ch8QIGKOXg70F4XU70z47XNvyWHK%2BrSiy9c9w%2FsZJSokRDOwmRPhbYFekPDGsvR6inSPiYBPCNi9VLotDL5ikRiXB2eEssZrQ8t84urfkbvhTG4ZS%2B5YFCSscEeRPNmcQJNSniPwWEJHPbwjflWhLPycBMYESs%2FtNlfzWPjNUgMhKNHRIybr%2BQsRtExh02Ml6%2FkHEaREZSxWBIyIz7hYzbIDLjYSPj9wsZb4DWDB9gfAEM3R8CVpr5FZSKmJJe9nUy9R%2FRy0OxEnyVIrUdYjluEMv8iw5VzcyexXN%2Bk9gMPKDL6xRX0qoO0Zk0iU59TGlY6Fi90px8iOn%2FmlMqUFrC5k%2BYdgpPkxSCOfB8yOxX2O01SSKYA4%2B7zX4F3l6TNIIpmaE7JGysekDQtVlrkksYOjx5AdDexGtek3xC%2Fu2Gio5VT0k7xaZJRkEyP2tY2Nj9wqZJhsAa%2BICP1S%2BGwGuSIbAGnudY9UC664CgSYpg8PDU09BuA4JxkySBNfAs1OrXsNy4SYbAGngWatVD6U6xaZIhsAYeSNv9CqTHTTIEbalNh0NzeSGtEny1F%2F52iGaThII98LQoL1vVF01rkk7Iv9tgselXyjpukk5wBj6o7dRNXKfYNEknOG3ZtC5dVJ1yKFZDdwhjk8yDPfDU1u7XbNNxk7SDPfDE1q4nth2zQn6TvMPg4amTdt2yQn6jyxsGzjzY%2FRr%2F9ptkHuy2Zmt3GDvkFUVK%2BPHyHB1i2CRDkX%2B%2FoeqX06%2B8yW%2BSb3AG7pmcfjHifpN8gzPwlSpOv%2BbM%2BY3yDQOPGZx6zNB1wN0o5TBweNz6gEXHAXeTTIIz8FlzeSWFvhg2pYqfGXzOJB33Rl2r2pe8g1tW6I81%2F9jieLu%2BOL5S%2F8B0xroWw08kFRDqHTSwAsnFO9XA6Pwa42uQkdQoyVd1iqtM2kPqDasy4HJQWYIgK7tIe4e%2BrDZOj9F1ZfcU4LKqrzDUiJfVNl4tvNPs8RC2pVm1d4ZohEpSGVMzVC28cBZGMDsrVvG2ID1oeUZ7aClVtOy6ZNY0INENyl5G%2FE2e%2BEgLihLlAboQGFdr6GtEQFKnUjmqKnVzXp4ogptM1ocrzF91AljMSiSZthopHTyMA%2FZWtIi3z63RbExlnpOS1DTVz0PxBif7vHhZ7VQE9piV%2FOVHh%2BdSV8UxH%2BlLuKmTQkkQwfMD0QKp5eMe2N0rR10bHloS6I2qtrnaytZNJLUpG8C6HGBbMuzzGp9FLMfNWOGA%2BMfCyDGgLgo8igLOly9EQbQoOohSWs%2FqlKAsY3iy9%2ByVikEa6xfh4lit7qOoBJ2%2Fn%2BXmtMO8gOSJvWaJb9ErzdnViWQxAWCv4QhhjGD4y78aw96qYZ8PcvwA9uRjgnFW2veRGMXd7ziE9Ii%2FAQ%3D%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E)
- **Files:** [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf) · [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf)

## 4. Database design (Phases II and IV)

![ERD](docs/design/erd.png)

The design has **12 tables in 3NF**:
- **From the raw data:** `DONORS`, `DONATIONS`, `DONATION_SITES`, `COMPONENT_TYPES`, `BLOOD_UNITS`, `RECALL_CAMPAIGNS`, and the junction table `DONOR_RECALLS`.
- **Operational:** `HOSPITALS`, `UNIT_ISSUES`, `EXPIRY_ALERTS`, `HOLIDAYS`, `AUDIT_LOG`.

It has 99 named constraints, all ENABLED and VALIDATED. The delete rules are CASCADE, SET NULL and NO ACTION, each justified.

- **Normalization**, UNF → 3NF on real rows, plus the field mapping: [docs/design/normalization.md](docs/design/normalization.md)
- **Data dictionary** (types, reasons, foreign-key decisions, indexes, views): [docs/design/data_dictionary.md](docs/design/data_dictionary.md) · ERD source: [docs/design/erd.mmd](docs/design/erd.mmd)

## 5. How to run

**Requirements:** an Oracle Database (23ai/26ai Free or later) with SQL*Plus (or SQL Developer, using F5 Run Script). Run each step **from the repository root**.

**Passwords:** scripts never contain passwords. When a script needs one, it asks for `admin_pwd`, `clerk_pwd` or `auditor_pwd`. Wherever this guide shows `<your_password>`, type your own password.

Connect as the admin user like this:

```
sqlplus brian_admin/<your_password>@//localhost:1521/wed_27267_brian_bloodtrack_db
```

| # | Run as | Script | Result |
|---|---|---|---|
| 1 | `sqlplus / as sysdba` | `@database/setup/01_create_pdb.sql` | PDB created, opened, state saved |
| 2 | SYSDBA | `@database/setup/02_create_user.sql` | `brian_admin` gets DBA |
| 3 | brian_admin | `@database/setup/03_tablespaces.sql` | data / index / temp tablespaces |
| 4 | SYSDBA | `@database/setup/04_archive_log.sql` | archive log mode (local install only) |
| 5 | brian_admin | `@database/setup/05_verify.sql` | Phase III checks |
| 6 | brian_admin | `@database/ddl/01_create_tables.sql` → `02_constraints.sql` → `03_indexes.sql` → `04_views.sql` | 12 tables, constraints, indexes, views |
| 7 | brian_admin | `@database/dml/05_staging_load.sql` → `06_clean.sql` → `07_load_tables.sql` | raw file loaded, cleaned, moved into the tables |
| 8 | brian_admin | `@tests/phase4/08_constraint_tests.sql` → `09_cascade_tests.sql` → `10_validation.sql` | constraint, delete-rule and validation tests |
| 9 | brian_admin | Phase V: `plsql/functions/01…04`, `plsql/procedures/01…03`, `plsql/packages/1_…spec`, `02_…body`, `plsql/cursors/01…`, `plsql/analytics/01…05` | functions, procedures, package, cursor, analyses |
| 10 | brian_admin | `@plsql/triggers/01_audit_and_clock.sql` → `02_fn_restricted_day.sql` → `03_simple_triggers.sql` → `04_compound_trigger.sql` | weekday/holiday rule and audit |
| 11 | brian_admin | `@plsql/security/01_roles_and_users.sql` → `02_safe_audit_search.sql` | roles, users, injection-safe search |
| 12 | brian_admin | `@tests/phase6/phase6_rule_tests.sql`, `@tests/phase6/phase6_security_tests.sql`, `@trace/trace_transactions.sql`, `@queries/phase6_audit_queries.sql` | Phase VI tests, trace, audit reports |
| 13 | brian_admin | `@innovation/01_job_objects.sql` → `02_create_job.sql` → `03_live_demo.sql` | nightly job created and demonstrated |

Phase V tests are in [tests/phase5/](tests/phase5/). Re-running step 6 drops the tables and their triggers, so run steps 10–13 again afterwards. Every script starts with a header giving the name, student ID, group and project, and spools its output to `screenshots/`.

## 6. PL/SQL, triggers and security

| Part | Objects | Task it solves |
|---|---|---|
| Functions | `fn_available_stock`, `fn_calculate_expiry_date`, `fn_is_donor_eligible`, `fn_donor_return_score`, `fn_restricted_day` | Stock count, expiry date from shelf life, donor eligibility, recall score, is today open for changes |
| Procedures | `pr_generate_expiry_alerts`, `pr_mark_expired_units`, `pr_update_recall_outcome`, `pr_record_donation`, `pr_nightly_run` | Alerts, expire old stock, record recall outcomes, record a donation and its units (56-day rule), the nightly run |
| Package | `pkg_blood_unit_management` | Groups the stock procedures with a private validation function |
| Cursor and analytics | `pr_list_available_units_bulk` (BULK COLLECT); 5 window-function analyses in `plsql/analytics/` | Stock listing; ranking donors, sites and components; monthly trends |
| Simple triggers | 9 × `trg_<table>_dml_rule` | No employee INSERT/UPDATE/DELETE on weekdays or public holidays of the upcoming month (ORA-20100 / ORA-20101) |
| Compound trigger | `trg_blood_units_compound` | Checks the rule once per statement, blocks issuing an expired unit (ORA-20102), writes one audit row per statement |
| Audit log | `AUDIT_LOG` via `pr_log_audit` (autonomous transaction) | Every attempt is logged with user, time, table, operation and ALLOWED/DENIED; denied rows survive the rollback |
| Access control | Roles `BLOODTRACK_EMPLOYEE` (`brian_clerk`) and `BLOODTRACK_AUDITOR` (`brian_auditor`) | Least privilege; no grants on `AUDIT_LOG`, `HOLIDAYS`, `TEST_CLOCK` |
| SQL injection | `fn_search_audit` | Bind variables for typed values, allow-list + `DBMS_ASSERT` for the sort column |

**More detail:**
- **Phase V:** [plsql/README.md](plsql/README.md)
- **Phase VI report:** [docs/phase6_report.pdf](docs/phase6_report.pdf), with the 8 answers and evidence
- **Audit queries:** [queries/phase6_audit_queries.sql](queries/phase6_audit_queries.sql)
- **TKPROF output:** [trace/](trace/)

## 7. Innovation – smart automation (DBMS_SCHEDULER)

This is the option named in Phase 0. The job `BLOODTRACK_NIGHTLY_JOB` runs `pr_nightly_run` every night at 00:00. It:
- marks expired units
- raises alerts for units expiring within 3 days
- builds a ranked recall list of 20 eligible donors
- writes a summary for the manager (`JOB_RUN_LOG`, `vw_manager_summary`)

It runs inside the database as the owner, so no password is stored. Every change still goes through the Phase VI triggers and the audit log. An employee using the same procedure on a weekday is still denied.

**Tool:** Oracle DBMS_SCHEDULER (Oracle AI Database 26ai Free 23.26) · **Details, how to run, screenshots:** [innovation/](innovation/)

## 8. Data pipeline, challenges and future work

![Data pipeline](docs/pipeline/data_pipeline.png)

**Challenges and how they were solved**
- **Hidden structure in the data.** Each raw row summarises a donor's whole history in five numbers. Normalizing it showed a hidden list of donations, and `Monetary` turned out to be derived (Frequency × 250 on all 748 rows).
- **Dates that do not exist.** The file only gives months before March 2007. Donations were rebuilt between the first and last month. Spacing them by whole months gave 43 duplicate dates, so they are spaced by days instead. 34 donors with several donations in one month are placed 7 days apart and flagged as estimated.
- **Raw file changed by Git.** Git converted the file's Windows line endings. `.gitattributes` now keeps `data/raw/` byte-for-byte as downloaded.
- **No EM Express in 26ai.** EM Express was removed, so SQL Developer's DBA panel was used as the brief allows. Archive logs were moved to drive D: because C: had only 2 GB free.
- **Testing a date-based rule on a weekday.** An owner-only test clock simulates weekends and holidays.
- **Keeping denied attempts.** Audit rows are written in an autonomous transaction, so they survive the rollback.
- **Scheduler transaction scope.** The job runs in its own transaction, so it only sees committed work. The demo commits the new donation first.
- **Old data against today's date.** The 2007 data is all expired today. The first nightly run correctly marked 941 units EXPIRED, and live donations recorded through `pr_record_donation` show the alerts working.

**Future work**
- An Oracle APEX screen for clerks that calls `pr_record_donation` and shows whether today is open for changes.
- E-mail or SMS to the manager and to recalled donors (UTL_MAIL / an SMS gateway), so the list reaches people without logging in.
- A trained return model (e.g. the RFMTC approach of Yeh et al., 2009) instead of the rule-based score.
- Blood group matching for hospital requests, and real data from a Rwandan blood centre, with permission.
- Read the test-clock date once per transaction, as recommended by the TKPROF comparison.

## 9. Repository structure

```
brian_27267_bloodTrack/
├── README.md
├── data/ raw/ · dataset_card.md
├── docs/
│   ├── research/ research_log.md
│   ├── proposal/ Brian_27267_Proposal.docx
│   ├── business_process/ business_process_diagram.pdf · business_process_explanation.pdf
│   ├── design/ normalization.md · erd.png · data_dictionary.md (+ erd.mmd)
│   ├── pipeline/ data_pipeline.png
│   ├── presentation/ wed_27267_brian_bloodtrack_presentation.pptx (+ Phase 0 slides)
│   └── phase6_report.pdf
├── database/setup/ 01_create_pdb.sql … 05_verify.sql
│   (Phase IV build: database/ddl/ 01–04 · database/dml/ 05–07)
├── plsql/ procedures/ · functions/ · packages/ · analytics/ · triggers/
│   (also cursors/ and security/)
├── queries/ audit log queries (phase6_audit_queries.sql) · test_queries.sql · execution_plan.sql
├── tests/ test scripts and results (README.md maps each test to its result) · phase4/ · phase5/ · phase6/
├── trace/ TKPROF output (t1_row_by_row, t2_set_based) · trace_transactions.sql
├── innovation/ README.md · source files (01–03 .sql) · screenshots/
└── screenshots/ evidence showing the PDB name · phase3/ · phase4/ · phase5/ · phase6/ · phase7/
```

## 10. References

- Beliën, J., & Forcé, H. (2012). Supply chain management of blood products: A literature review. *European Journal of Operational Research, 217*(1), 1–16. https://doi.org/10.1016/j.ejor.2011.05.026
- Nisingizwe, M. P., Ndishimye, P., Swaibu, K., Nshimiyimana, L., Karame, P., Dushimiyimana, V., Musabyimana, J. P., Musanabaganwa, C., Nsanzimana, S., & Law, M. R. (2022). Effect of unmanned aerial vehicle (drone) delivery on blood product delivery time and wastage in Rwanda: A retrospective, cross-sectional study and time series analysis. *The Lancet Global Health, 10*(4), e564–e569. https://doi.org/10.1016/S2214-109X(22)00048-1
- Oracle. (n.d.). DBMS_SCHEDULER. In *Oracle Database PL/SQL packages and types reference* (19c). https://docs.oracle.com/en/database/oracle/oracle-database/19/arpls/DBMS_SCHEDULER.html
- World Health Organization. (2026, June 12). *Blood safety and availability* [Fact sheet]. https://www.who.int/news-room/fact-sheets/detail/blood-safety-and-availability
- Yeh, I.-C. (2008). *Blood Transfusion Service Center* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5GS39
- Yeh, I.-C., Yang, K.-J., & Ting, T.-M. (2009). Knowledge discovery on RFM model using Bernoulli sequence. *Expert Systems with Applications, 36*(3), 5866–5871. https://doi.org/10.1016/j.eswa.2008.07.018

All sources, with key findings and gaps: [docs/research/research_log.md](docs/research/research_log.md).
