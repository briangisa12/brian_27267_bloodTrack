# Innovation – Smart automation with DBMS_SCHEDULER

**Option:** Smart automation (the option named in the Phase 0 proposal, unchanged).
**Tool:** Oracle `DBMS_SCHEDULER`, in Oracle AI Database 26ai Free 23.26, PDB `wed_27267_brian_bloodtrack_db`.

## What it does

Every night at 00:00 the database works on its own. Nobody has to open a screen. The job `BLOODTRACK_NIGHTLY_JOB` runs the procedure `pr_nightly_run`, which:

1. **Marks expired stock:** calls the Phase V package procedure `pkg_blood_unit_management.mark_expired_units`, which sets every AVAILABLE unit past its expiry date to EXPIRED.
2. **Raises expiry alerts:** calls `pkg_blood_unit_management.generate_expiry_alerts(3)` for every unit that expires within 3 days.
3. **Builds tonight's recall list:** creates the campaign `Nightly recall YYYY-MM-DD` and adds the 20 best donors to call. A donor must be ACTIVE (Phase V `fn_is_donor_eligible`) and have last donated at least 56 days ago. Donors are ranked by a return score: donors who came back at their last recall come first, then donors with the most past donations.
4. **Reports to the manager:** writes one row to `JOB_RUN_LOG`. The view `vw_manager_summary` shows it with stock, open alerts and denied attempts from the last 24 hours.

It also adds `pr_record_donation`, which records a donation and creates its three blood units with expiry dates. It refuses a donor who gave blood less than 56 days ago (ORA-20120).

**Why it helps:** the problem from Phase 0 is units expiring on the shelf and donors not being called back. Each morning the recall officer finds a ranked list, the inventory officer finds the units to use first, and the manager finds one summary row, all prepared overnight.

## Security: the tool cannot bypass the rules

- **No password is stored.** The job belongs to `BRIAN_ADMIN` and runs inside the database, so it needs no connection string.
- **The business rules stay in PL/SQL and triggers.** The job only calls procedures. Every change it makes passes through the Phase VI triggers, and the job's changes appear in `AUDIT_LOG` with `performed_by = BRIAN_ADMIN`.
- **The schema owner (system jobs) is not an employee, so the weekday rule does not stop the nightly job.** Employees using the same procedures are still blocked: `BRIAN_CLERK` calling `pr_record_donation` on a weekday gets ORA-20100.
- **Least privilege:** employees may only execute `pr_record_donation`. Auditors may only read `vw_manager_summary` and `JOB_RUN_LOG`.

## How to connect and run

Run from the repository root, connected as the admin user. Replace `<your_password>` with your own password; it is never stored in the repository.

```
sqlplus brian_admin/<your_password>@//localhost:1521/wed_27267_brian_bloodtrack_db
```

Or in SQL Developer: a connection to `localhost:1521`, service name `wed_27267_brian_bloodtrack_db`, user `brian_admin`.

| Step | Script | What it does |
|---|---|---|
| 1 | `@innovation/01_job_objects.sql` | Creates `JOB_RUN_LOG`, `pr_record_donation`, `pr_nightly_run`, `vw_manager_summary` and grants |
| 2 | `@innovation/02_create_job.sql` | Creates and enables `BLOODTRACK_NIGHTLY_JOB` (daily 00:00) |
| 3 | `@innovation/03_live_demo.sql` | Live demo: records a donation from 3 days ago, shows the 56-day rule, runs the job now, shows the summary, the new platelet alert, the recall list and the scheduler history |

The demo can be run again at any time: each run picks the next donor without a recent donation. Results are spooled to `screenshots/phase7/`.

## Results of the run on 2026-12-08

- **The job ran through the scheduler:** status SUCCEEDED in `user_scheduler_job_run_details`.
- **The first run marked the 941 historical 2007 units EXPIRED**, because they really are expired today.
- **It built a recall list of 20 donors** for `Nightly recall 2026-12-08`.
- **The second run raised 2 expiry alerts.** One is for the platelet unit of the donation recorded 3 days earlier, which expires on 2026-12-10.
- **The 56-day rule** rejected a second donation from the same donor with ORA-20120.

**The job also ran on its own.** The PC was off at midnight on 2026-12-09, and the scheduler ran the missed run at 06:38 when the database started again (run 3 in `vw_manager_summary`, see screenshot 02).

## Screenshots (SQL Developer, connected to `wed_27267_brian_bloodtrack_db`)

| File | Shows |
|---|---|
| [01_record_donation_and_56_day_rule.png](screenshots/01_record_donation_and_56_day_rule.png) | New donation with its 3 units and days left (PLT expires in 2 days); the same donor refused, ORA-20120 |
| [02_job_run_manager_summary.png](screenshots/02_job_run_manager_summary.png) | `RUN_JOB` succeeded; `vw_manager_summary` with the live run (09:31), the automatic night run (06:38) and the first day's run |
| [03_nightly_recall_list.png](screenshots/03_nightly_recall_list.png) | Tonight's ranked recall list `Nightly recall 2026-12-09` |
| [04_job_in_sql_developer_scheduler.png](screenshots/04_job_in_sql_developer_scheduler.png) | `BLOODTRACK_NIGHTLY_JOB` under Scheduler → Jobs |

The full output of each run is spooled to [../screenshots/phase7/](../screenshots/phase7/).
