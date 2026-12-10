# Research Log — FitTrack Gym Operations

**Student:** Ikuzwe Shema Elie · **Student ID:** 28924 · **Group:** Wednesday
**Course:** PL/SQL Database Development · **Project:** FitTrack Gym Operations
**Research window:** 22 November – 11 December 2026

This is the working record of what was investigated while building FitTrack, where
the answer came from, and what changed because of it. It is deliberately not a
bibliography: every entry ends with a decision or a documented dead end. Vendor
documentation was preferred over blog posts, and every database claim was checked
against the live PDB `WED_28924_ELIE_FITTRACK_DB` before it was written into a
script.

Entries are numbered `R-nn`; sources are numbered `S-nn` and listed in
[§11](#11-source-register).

---

## Contents

- [1. Method](#1-method)
- [2. Findings that changed the design](#2-findings-that-changed-the-design)
- [3. Dataset and domain](#3-dataset-and-domain)
- [4. Database design and loading](#4-database-design-and-loading)
- [5. PL/SQL and security](#5-plsql-and-security)
- [6. Performance](#6-performance)
- [7. Web application](#7-web-application)
- [8. Testing and live defence](#8-testing-and-live-defence)
- [9. Options researched and rejected](#9-options-researched-and-rejected)
- [10. Open questions](#10-open-questions)
- [11. Source register](#11-source-register)

---

## 1. Method

1. **Find the primary source.** For Oracle behaviour that meant the 21c SQL
   Reference, PL/SQL Language Reference, Security Guide and SQL*Loader guide.
   For the web client it meant the Next.js and node-oracledb documentation.
2. **Write a small probe.** Most questions were answered by a throwaway script
   run as the real login, not by the schema owner, because privileges and role
   state change the answer.
3. **Record the outcome in the place that will use it.** A finding that affects a
   load rule goes into `data/dataset_card.md`; one that affects a schema rule goes
   into `docs/design/normalization.md`; one that affects runtime behaviour goes
   into a PL/SQL script and a test.
4. **Keep the probe.** The useful probes became `tests/` scripts or `trace/`
   experiments so the claim can be reproduced.

The project used the live database as the referee. Where documentation and
observed behaviour disagreed, the observed behaviour was recorded as a known
limit (for example, role state inside a definer-rights trigger, `R-13`).

---

## 2. Findings that changed the design

| # | Finding | What changed | Where |
|---|---|---|---|
| 1 | 676 `renewal_id` values repeat in the raw renewal file | A retry became a second `PAYMENT` row, not a second subscription | `docs/design/normalization.md` §4.2, `database/dml/07_load_tables.sql` |
| 2 | 931 billing cycles disagree with the plan duration | `SUBSCRIPTION.end_date` is stored instead of derived | `docs/design/normalization.md` §5.2 |
| 3 | 28 of 29 cities disagree on `city_tier` | One dominant tier per branch, with a lexical tie-break | `database/dml/06_clean.sql` |
| 4 | Trigger bodies run with definer's rights; `USER` is the schema owner | Audit stores `SYS_CONTEXT('USERENV','SESSION_USER')` | `plsql/procedures/04_prc_log_attempt.sql` |
| 5 | Roles are not visible inside a definer-rights trigger | The weekday bypass became grant-based, not `SET ROLE`-based | `plsql/functions/06_fn_dml_decision.sql`, `database/setup/08_role_lookup_grant.sql` |
| 6 | A row trigger never fires for an `UPDATE` that matches zero rows | `ATTENDANCE` uses a compound trigger and audits in `AFTER STATEMENT` | `plsql/triggers/02_trg_attendance_compound.sql` |
| 7 | 200 row-by-row inserts caused 200 autonomous commits | High-volume paths use set-based DML; attendance audits once per statement | `trace/`, `docs/phase6_report.pdf` §4 |
| 8 | Oracle hides role state from the trigger, so `SET ROLE NONE` cannot prove denial | Denial tests log in as the real `ft_app` / `ft_clerk` / `ft_outsider` users | `tests/plsql/06`–`09` |

---

## 3. Dataset and domain

### R-01 — Which dataset can support members, billing and attendance?

**Question.** The proposal needs three facts per member: who they are, what they
paid, and when they visited. Which public dataset carries all three with a
joinable key?

**Sources.** S-01 (Kaggle dataset page), raw files in `data/raw/`.

**Finding.** The *Indian Gym Engagement & Retention Dataset* contains five
CSVs. Three join cleanly on `member_id`:

| File | Rows | Grain |
|---|---|---|
| `members_master.csv` | 17,500 | one member |
| `subscription_renewal_records.csv` | 45,764 | one billing cycle |
| `gym_checkin_workout_logs.csv` | 108,744 | one visit |

The other two (`app_engagement_events.csv`, `streak_history_episodes.csv`) are
in-app events and streak episodes. The dataset is **fully synthetic** and
published under **CC0 1.0**, so there is no real personal data to anonymise. A
cross-file check found **0 orphan member IDs** and **0 visits before `join_date`**.

**Decision.** Use the three core files. Keep the other two in `data/raw/` so the
download stays byte-identical to the published checksums, but do not model them —
the proposal puts the mobile app out of scope. Recorded in
`data/dataset_card.md` §3 and §8 of `docs/design/normalization.md`.

### R-02 — What is one row, and which quality defects change the schema?

**Question.** Before choosing keys, what does one record actually represent, and
which defects are structural rather than cosmetic?

**Sources.** Profiling queries against the raw CSVs; results consolidated in
`data/dataset_card.md`.

**Findings that mattered.**

| Finding | Count | Consequence |
|---|---|---|
| Duplicate `renewal_id` (UPI retries) | 676 of 45,764 | `renewal_id` cannot be the subscription primary key alone |
| Billing cycle length ≠ plan duration | 931 | `end_date` is independent data, not a derivation |
| `duration_minutes` ≠ checkout − checkin | 86,045 of 95,600 | The two columns measure different things; keep both |
| Blank `date_of_birth` | 540 | `MEMBER.date_of_birth` must be nullable |
| Blank `checkout_datetime` | 13,144 | `ATTENDANCE.checkout_time` must be nullable |
| Blank `trainer_id` | 96,099 (88.4%) | `trainer_id` nullable; only personal-training rows carry it |
| Members with no visits | 1,763 | An inner join would silently drop 10% of members |
| `discount_applied` = `discount_pct > 0` | 0 exceptions | Drop the redundant flag |
| No payment date in the source | — | Use subscription start date as a documented proxy |

**Decision.** Model the defects instead of hiding them: a retry is a payment
attempt, a short cycle is a real row, and nullable columns stay nullable. The
`PAYMENT.pay_date` proxy is stated in the README's known limits and in the data
dictionary. Recorded in `data/dataset_card.md` §4 and README §"Data-quality
decisions".

### R-03 — Which normal form is actually needed?

**Question.** The raw export repeats member attributes on every renewal and puts
renewals and visits in repeating groups. How far should normalisation go?

**Sources.** `docs/design/normalization.md` (UNF → 1NF → 2NF → 3NF walk-through);
the relational-model definitions of 1NF/2NF/3NF.

**Finding.** The export is UNF because one member row carries two repeating
groups (renewals and visits). 1NF gives each event its own table. 2NF moves member
attributes out of the renewal key, and also splits the payment attempt from the
subscription because `renewal_id` is not unique. 3NF moves `city`/`city_tier`/
`state` to `BRANCH`, plan duration to `MEMBERSHIP_PLANS`, and trainer attributes
to `TRAINERS`.

Two deliberate exceptions were kept:

- `SUBSCRIPTION.end_date` stays even though it *looks* derived, because 931 rows
  prove it is not.
- `ATTENDANCE.duration_minutes` stays even though it *looks* derived, because it
  disagrees with the timestamps on 90% of rows.

**Decision.** Nine tables in 3NF, with the two measured exceptions documented.
`discount_applied` is dropped because it is functionally determined by
`discount_pct`. The result is the 9-table schema in `database/ddl/01_create_tables.sql`.

### R-04 — How should city spellings and tiers be resolved?

**Question.** Raw `city` has 81 strings for 29 cities and `city_tier` conflicts
inside almost every city. Which value wins?

**Sources.** Raw-value counts in `data/dataset_card.md` §4.1; branch-level
inspection in `docs/design/normalization.md` §5.1.

**Finding.** Branch `BR-033` alone contains six spellings of two cities
(`Bangalore`, `Bengaluru`, with leading/trailing spaces). Twelve of 40 branches
are split this way. `city_tier` is not unique for 28 of 29 cities (Bangalore has
765 Tier1, 10 Tier3 and 3 Tier2 rows).

**Decision.** Trim and canonicalise spellings first (`Bengaluru` → `Bangalore`,
`Gurugram` → `Gurgaon`), then treat city as a property of the branch and pick the
dominant tier per branch, with a lexical tie-break for determinism. Implemented
in `database/dml/06_clean.sql`; rationale in `docs/design/normalization.md` §5.1.

---

## 4. Database design and loading

### R-05 — How is the PDB created and kept open?

**Question.** The project needs its own pluggable database with a predictable
service name, not a schema inside XE's default PDB.

**Sources.** S-02 (`CREATE PLUGGABLE DATABASE`), S-03 (`ALTER PLUGGABLE
DATABASE`).

**Finding.** A PDB is created from the seed with an admin user, and its service
name follows the PDB name. The PDB must be opened and its open mode saved, or it
returns to `MOUNTED` after a container restart. Tablespaces belong *inside* the
PDB; archive logging is a CDB-root setting.

**Decision.** Three separate scripts, because they run in different containers:

| Script | Runs in | Purpose |
|---|---|---|
| `database/setup/01_create_pdb.sql` | CDB root | create `WED_28924_ELIE_FITTRACK_DB` |
| `database/setup/03_tablespaces.sql` | PDB | `FITTRACK_DATA`, `FITTRACK_IDX` |
| `database/setup/04_archive_log.sql` | CDB root | enable archive logging |

The split is repeated in README §"Running the project from scratch" so the
commands are not run in the wrong container by mistake.

### R-06 — How do the CSVs get into staging without hand-editing them?

**Question.** The files are large, contain mixed date formats and quoted text,
and must not be modified in `data/raw/`.

**Sources.** S-04 (Oracle SQL*Loader).

**Finding.** SQL*Loader can load the files as text into staging tables with a
control file per source, `TRUNCATE` for repeatable runs, and no transformation in
the file itself. Dates are easier to parse in SQL after load than in the control
file, because the same column contains `dd-mm-yyyy` and `yyyy/mm/dd`.

**Decision.** Load raw text into `STG_MEMBERS`, `STG_SUBSCRIPTIONS` and
`STG_ATTENDANCE`; clean and convert in `database/dml/06_clean.sql`; insert into
the target tables in `database/dml/07_load_tables.sql`. Control files are
`database/dml/load_*.ctl`.

### R-07 — How are two date formats parsed in one column?

**Question.** `join_date`, `date_of_birth` and the billing dates mix
`dd-mm-yyyy` and `yyyy/mm/dd`; 540 dates of birth are blank.

**Sources.** Oracle SQL Reference `TO_DATE` (S-17); live probes against the
staging table.

**Finding.** `TO_DATE` with an explicit format mask fails the whole row when the
format does not match, so a single mask cannot parse both layouts. A conditional
expression that tries the first mask and falls back to the second handles both,
and `NULL` stays `NULL` when the source is blank.

**Decision.** Parse with an explicit first mask and a fallback, never rely on
`NLS_DATE_FORMAT`. Blank dates become `NULL`; the counts (9,253 / 7,707 / 540 for
date of birth) are recorded in `data/dataset_card.md` §4.1.

### R-08 — Which keys and constraints belong in the DDL?

**Question.** The data has natural keys (`member_id`, `checkin_id`,
`renewal_id`) and surrogate keys. Which should the schema use?

**Sources.** `docs/design/data_dictionary.md`; raw uniqueness counts; Oracle
constraint behaviour observed in the PDB.

**Finding.** `member_id` and `checkin_id` are unique in the source and are
stable business identifiers, so they are usable primary keys. `renewal_id` is
not unique, so `SUBSCRIPTION` needs its own key and `PAYMENT` needs a key that
includes the attempt sequence. Foreign keys are safe because there are zero
orphans. Enum-like text columns benefit from `CHECK` constraints, and the domain
values were counted before the constraints were written.

**Decision.** Use the natural key where it is proven unique, add surrogate keys
where it is not, and constrain every enum that the source actually uses.
`database/ddl/02_constraints.sql` and `database/ddl/03_indexes.sql` hold the
result; the tests in `tests/database/` prove the constraints reject bad data and
that the intended cascades behave.

### R-09 — Which views are worth creating?

**Question.** The Phase IV queries repeat joins for daily attendance and branch
directory. Should those be views or repeated SQL?

**Sources.** `queries/phase4_queries.sql`; `database/ddl/04_views.sql`.

**Finding.** Two read patterns are reused by both SQL*Plus checks and the web
dashboard: daily attendance totals and the branch/city directory. Keeping them as
views gives one definition of "attendance day" and one definition of a branch's
city, instead of two that can drift.

**Decision.** Create `vw_daily_attendance` and `vw_branch_directory` as regular
views. They are cheap at this volume; materialised views were considered and
rejected (`§9`).

---

## 5. PL/SQL and security

### R-10 — Where should the business rules live?

**Question.** The web form can validate a payment, and the database can validate
it. Which one is authoritative?

**Sources.** Oracle PL/SQL Language Reference (packages, functions, procedures);
the project proposal's requirement that the database enforce the rules.

**Finding.** A rule in the app is bypassed by any other client, including
SQL*Plus. A rule in a package is bypassed by a direct `INSERT`. Only a trigger
sees every write, and only a package gives the app one stable API.

**Decision.** Two layers: `FITTRACK_API` is the application contract
(`prc_record_payment`, `prc_update_member_goal`, `fn_is_active`, and the other
read functions); guard triggers enforce the calendar rule on the tables
themselves. The web app calls the package, but a direct write is still stopped
by the trigger. Install order is `plsql/00_install.sql` and
`plsql/06_install_phase6.sql`.

### R-11 — How is the weekday/public-holiday rule split?

**Question.** The rule has two parts: is this date blocked, and may this session
bypass the block? Should one function answer both?

**Sources.** S-05 (`CREATE TRIGGER`); internal Phase VI design.

**Finding.** Separating them makes the calendar testable with real dates
(Saturday 12-DEC-2026 open, Monday 14-DEC-2026 blocked) without needing a
session or a trigger. The session decision can then be tested with the real
logins. `HOLIDAYS` and `AUDIT_LOG` must stay outside the rule, or the guard would
block the calendar it reads and its own audit writes.

**Decision.** `fn_day_is_locked(p_date)` answers only the calendar question:
`'Y'` for Monday–Friday or a stored holiday, `'N'` only for a weekend that is not
a holiday. `fn_dml_decision` answers the session question. Guard triggers call
both. This split is documented in `docs/phase6_report.pdf` §1.

### R-12 — Why a compound trigger for `ATTENDANCE`?

**Question.** `ATTENDANCE` receives batch inserts. Does a row trigger scale, and
what happens to an `UPDATE` that matches no rows?

**Sources.** S-05 (`CREATE TRIGGER` compound-trigger section); the trace
experiment in `trace/`.

**Finding.** A row trigger fires once per row, so a 500-row statement performs
500 calendar lookups and 500 autonomous audit commits. Worse for correctness, a
row trigger cannot fire when the statement matches zero rows, so a blocked
`UPDATE ... WHERE member_id = 'missing'` would leave no audit record at all. A
compound trigger can decide once in `BEFORE STATEMENT`, block on the first row in
`BEFORE EACH ROW`, and write exactly one audit row in `AFTER STATEMENT` — which
also runs when no row matched.

**Decision.** `ATTENDANCE` uses `trg_guard_attendance` with the three timing
points. Tables that only receive single-row application writes keep simple row
triggers. The zero-row case is explicitly handled and commented in
`plsql/triggers/02_trg_attendance_compound.sql`.

### R-13 — How does the audit record survive a rollback, and who is the user?

**Question.** A denied write raises an error, the statement rolls back — why does
the audit row remain? And which user should it name when the trigger runs as the
schema owner?

**Sources.** S-06 (`AUTONOMOUS_TRANSACTION`); S-07 (`DBA_ROLE_PRIVS`); S-08
(`SESSION_ROLES`); live probes as `FT_CLERK` and `FT_APP`.

**Finding.** `PRAGMA AUTONOMOUS_TRANSACTION` gives the logger its own
transaction, so its `COMMIT` survives the rollback of the denied statement.
Triggers run with definer's rights, so `USER` inside the trigger is
`ELIE_SHEMA`; the real login is `SYS_CONTEXT('USERENV','SESSION_USER')`.

**Decision.** `prc_log_attempt` is autonomous and commits before the denial is
raised. It stores `SESSION_USER`, never `USER`. The denial path logs first, then
calls `RAISE_APPLICATION_ERROR(-20010, ...)`, so the evidence exists even though
the data change does not. The test rolls back before counting `DENIED` rows.

### R-14 — Why is the weekday bypass grant-based instead of `SET ROLE`-based?

**Question.** The first design let an administrator bypass the rule by enabling
`FT_ADMIN`. Inside the trigger, the bypass never fired. Why?

**Sources.** S-07 (`DBA_ROLE_PRIVS`), S-08 (`SESSION_ROLES`), live probes as
`ELIE_SHEMA`, `FT_APP` and `FT_APP_ADMIN`.

**Finding.** Oracle does not expose enabled roles inside a definer-rights
trigger. `SESSION_ROLES` is empty there even when the session has the role
enabled, so a check against `SESSION_ROLES` can never see `FT_ADMIN`. The role
*is* visible in `DBA_ROLE_PRIVS` as a grant to the login user. This was a real
defect: the allowed-write path worked in SQL*Plus but not through the app's
definer-rights trigger.

**Decision.** `fn_dml_decision` reads the default `FT_ADMIN` grant from
`DBA_ROLE_PRIVS` for `SESSION_USER`, rather than trusting role state. The
function needs a direct `SELECT` on `SYS.DBA_ROLE_PRIVS`; that grant is in
`database/setup/08_role_lookup_grant.sql` (run as SYSDBA in the PDB). The
rejected alternative — teaching every caller to `SET ROLE` — is recorded in §9.
This finding is also a known limit in the README because it is Oracle behaviour,
not a bug we can remove.

### R-15 — Which privileges do the roles and logins need?

**Question.** How do we give employees the DML they need, auditors read-only
access to the log, and outsiders nothing — without granting privileges to users
directly?

**Sources.** S-10 (Oracle Database Security Guide); `database/setup/06_phase6_roles.sql`,
`database/setup/07_phase7_app.sql`; live login tests.

**Finding.** Oracle privileges can be granted to roles, and a login can have a
default role. Direct grants to users are harder to audit and do not survive a
role redesign. `AUDIT_LOG` and `HOLIDAYS` must not be writable by employees, or
they can erase evidence or change the calendar. The app should not log in as the
schema owner.

**Decision.**

| Principal | Role / grant | Purpose |
|---|---|---|
| `FT_EMPLOYEE` | DML on the five operational tables, `SELECT` on reference tables and `HOLIDAYS` | clerk work |
| `FT_ADMIN` | holiday/reference maintenance and the weekday bypass | administrator |
| `FT_AUDITOR` | `SELECT` on `AUDIT_LOG` and the views | read-only audit |
| `FT_APP` | `FT_EMPLOYEE` + `FT_AUDITOR`, `EXECUTE` on the API | web app |
| `FT_APP_ADMIN` | `FT_ADMIN` + `FT_AUDITOR` | allowed-write demo |
| `FT_CLERK` | `FT_EMPLOYEE` | denial demo |
| `FT_OUTSIDER` | create session only | least-privilege proof |

The app sets `CURRENT_SCHEMA = ELIE_SHEMA` after connecting, so its SQL uses
plain table names while privileges stay those of `FT_APP`.

### R-16 — How is SQL injection prevented and demonstrated?

**Question.** The app accepts a member ID, amount and date. Where could input
become SQL text, and how is that proved?

**Sources.** S-11 (OWASP SQL Injection), S-09 (`DBMS_ASSERT`); the test
`tests/plsql/05_sql_injection_tests.sql`.

**Finding.** Static SQL with bind variables cannot treat input as syntax.
Dynamic SQL built by concatenation can: the payload `X' OR '1'='1` returns every
member when concatenated, and zero rows when bound. Object names cannot be bound,
so they need `DBMS_ASSERT.SIMPLE_SQL_NAME`, which accepts `MEMBER` and rejects
`MEMBER WHERE 1=1` with `ORA-44003`. Least privilege limits the damage even if a
statement were compromised, because `FT_EMPLOYEE` cannot read `AUDIT_LOG` or write
`HOLIDAYS`.

**Decision.** All application and package SQL is static and bound. Dynamic SQL is
limited to identifiers and guarded by `DBMS_ASSERT`. The package API
`fittrack_api.fn_is_active` is tested with the same payload and returns `N`, not
every row. The audit filter in the web app binds the user filter, so the payload
is matched literally and returns zero rows.

### R-17 — How is the calendar rule tested outside a weekend?

**Question.** A rule that depends on `SYSDATE` is hard to test on a Wednesday.
Can the test fake the date without adding a test-only switch to the rule?

**Sources.** S-05 (`CREATE TRIGGER`), internal Phase VI testing notes; live runs
on 9–11 December 2026.

**Finding.** The pure function is easy: pass explicit dates. The trigger has no
date parameter, so its denial path can be forced by storing *today* as a public
holiday — the rule then blocks on any weekday. The allowed path needs a real
weekend, or a DBA can freeze `SYSDATE` with `ALTER SYSTEM SET FIXED_DATE` for the
duration of a script. A test-only bypass would mean the tested rule is not the
production rule.

**Decision.** Tests cover the function with fixed dates and cover the triggers by
seeding today as a holiday. Weekend-only allow tests print `SKIP` on a weekday
rather than weakening the rule. `FIXED_DATE` is a documented DBA procedure, not a
code path, and is reset immediately. See `docs/phase6_report.pdf` §7.

---

## 6. Performance

### R-18 — What does per-row auditing actually cost?

**Question.** The row-by-row tests prove correctness. Do they also prove the
design is affordable at batch size?

**Sources.** Oracle SQL Trace and TKPROF output in `trace/`; `docs/phase6_report.pdf`
§4.

**Finding.** Two scripts insert 200 `ATTENDANCE` rows — one with a PL/SQL loop,
one with a single `INSERT ... SELECT ... CONNECT BY`. The loop produced 200
executes, 200 trigger firings, 200 audit rows and 200 autonomous commits, with
repeated `log file sync` waits. The set-based statement produced 1 execute,
1 trigger firing and 1 audit commit.

**Decision.** Use set-based DML for loads and batch operations. Keep the
statement-level audit path on high-volume tables (`ATTENDANCE`). Keep row-level
guards on tables that only receive single-row changes from the application. The
formatted TKPROF reports are kept in `trace/` so the measurement can be checked.

---

## 7. Web application

### R-19 — How does Node.js talk to Oracle without the Instant Client?

**Question.** The demo machine should not need a separate Oracle client
installation. Can the app connect with the driver alone?

**Sources.** S-12 (node-oracledb documentation).

**Finding.** node-oracledb supports a **thin mode** that talks to Oracle directly
and does not need Instant Client. It provides a connection pool, bind variables
and `ALTER SESSION` support. Credentials belong in server-side configuration,
never in the browser bundle.

**Decision.** Use `node-oracledb` in thin mode with a small pool in
`innovation/fittrack-web/lib/db.ts`. Connection values live in `.env.local`
(git-ignored); `.env.example` has placeholders only. Every connection sets
`CURRENT_SCHEMA = ELIE_SHEMA`.

### R-20 — Where does database code run in a Next.js app?

**Question.** A browser must never receive the Oracle password. Which Next.js
feature keeps queries on the server?

**Sources.** S-13 (Next.js App Router documentation), S-14 (`server-only`).

**Finding.** Server Components and Server Actions execute on the server, and
Route Handlers can expose read-only JSON endpoints. `server-only` makes an
accidental client import a build error rather than a leaked credential.

**Decision.** All Oracle access is in server components, server actions and route
handlers; `lib/db.ts` imports `server-only`. The pages call the package for
writes, and the denial message from Oracle is displayed verbatim. No database
credential or connection string is present in the client bundle.

### R-21 — Which UI pieces are worth taking from libraries?

**Question.** The dashboard needs charts, tables, dialogs, date pickers and a
responsive shell. Build them or adopt them?

**Sources.** S-15 (shadcn/ui), S-16 (Recharts).

**Finding.** shadcn/ui provides accessible primitives copied into the repository,
so they can be styled without a runtime component dependency. Recharts provides
composable charts that fit the dashboard's small data volume. Neither is a
source of truth for the data; both only render what the server sends.

**Decision.** Use shadcn/ui primitives and Recharts for the dashboard, keeping
the visual system in `app/globals.css` and the queries in `lib/queries.ts`. The
charts read live from Oracle; there is no mocked series.

---

## 8. Testing and live defence

### R-22 — How does a SQL test report pass or fail to a shell runner?

**Question.** The tests are SQL*Plus scripts. How can `run_all.sh` tell success
from failure without parsing prose?

**Sources.** S-18 (Oracle SQL*Plus User's Guide); `tests/` scripts.

**Finding.** SQL*Plus can stop on the first SQL error and return a failure exit
code. A script can also print a `PASS:` line for each assertion. Combining an
exit code with at least one `PASS:` line distinguishes "all assertions ran and
passed" from "the script died before the first assertion".

**Decision.** Every test prints `PASS:` lines. The runner injects
`WHENEVER SQLERROR EXIT FAILURE ROLLBACK`, requires exit 0 and at least one
`PASS:`, and saves the full log under `tests/results/<run>/` with a generated
`summary.md`. The runner is `tests/run_all.sh`; the coverage table is
`tests/README.md`.

### R-23 — Why do the denial tests log in as real users?

**Question.** Can a single owner session prove that an employee is denied by
using `SET ROLE NONE`?

**Sources.** S-07, S-08; live probes.

**Finding.** No. Inside a definer-rights trigger the role state is not visible,
so `SET ROLE NONE` does not reproduce what a real employee session sees. A test
that runs as the owner can pass while the production path fails. The honest test
is a separate connection as `FT_CLERK`, `FT_OUTSIDER` or `FT_APP`.

**Decision.** `tests/plsql/06_privilege_outsider.sql`,
`07_privilege_clerk.sql` and `09_employee_denial.sql` connect as the real login.
The runner passes passwords through environment variables; no password is stored
in the repository. This is also why the audit row names `FT_CLERK` rather than
the schema owner.

### R-24 — What did the full suite prove?

**Question.** After the role-lookup fix and the test consolidation, does the
whole system still behave as designed?

**Sources.** `tests/results/` runs on 11 December 2026; live PDB counts.

**Finding.** The suite covers compilation, package behaviour, expiry alerts,
constraints, cascades, validation, SQL injection, outsider/clerk denials, and the
Phase VI compile check. The final saved run passed all 12 scripts. Live counts
after the run matched the documented load: 17,500 members, 40 branches, 4 plans,
50 trainers, 45,088 subscriptions, 45,764 payments and 108,744 visits.

**Decision.** Treat the suite as the regression gate for the Phase VII demo. The
demo order is `/api/health` → dashboard → weekday-denied payment → audit
`DENIED` row → injection returns zero → restart as `ft_app_admin` for an allowed
write. See `innovation/README.md` §"Demo order".

---

## 9. Options researched and rejected

| Option | Why it was considered | Why it was rejected |
|---|---|---|
| `SET ROLE` / `SESSION_ROLES` for the weekday bypass | Natural way to express "admin mode" | Role state is not visible inside a definer-rights trigger; the bypass silently never fired. Replaced by the `DBA_ROLE_PRIVS` grant lookup (`R-14`). |
| Simple row triggers for `ATTENDANCE` | Simpler than a compound trigger | 500 rows = 500 lookups and 500 autonomous commits; a zero-row update is never audited (`R-12`, `R-18`). |
| Storing `member_status` | Avoid computing active/expired | It is a function of `end_date` and today; it would go stale. `fn_is_active` computes it (`normalization.md` §6). |
| Deriving `end_date` from plan duration | Removes a column | 931 cycles disagree with the plan duration, so the derivation is wrong (`R-02`). |
| Deriving `duration_minutes` from timestamps | Removes a column | Disagrees on 90% of rows; the two measure different things (`R-02`). |
| Materialised views for the dashboard | Faster reads | Unnecessary at 108k visits, and they add refresh logic the project does not need. Regular views are enough (`R-09`). |
| Client-side database access from the browser | Simpler app architecture | Would expose credentials and bypass the package/trigger rules. Rejected in favour of server-only access (`R-20`). |
| Loading the two unused CSVs | "Use all the data" | The proposal puts the mobile app out of scope; loading them would add tables nothing reads (`R-01`). |
| Test-only `SYSDATE` switch in the rule | Makes weekday tests easy | The tested rule would no longer be the production rule; use a holiday fixture or `FIXED_DATE` (`R-17`). |
| Hard-coding the admin username in `fn_dml_decision` | Simple bypass check | Brittle and not portable; use the role grant (`R-14`). |
| A second endpoint for payment uploads | Reuse existing JSON API | The existing package API already fits; a second endpoint would duplicate validation (`README` design principle). |

---

## 10. Open questions

These are real limits, not hidden work:

1. **Movable holidays.** Eid, Good Friday and Umuganura change every year. A
   missing `HOLIDAYS` row means "not a holiday". An official calendar source
   would remove the manual seed.
2. **Payment date.** The source has no payment timestamp, so `pay_date` is the
   subscription start date. A real system would capture it at the till or gateway.
3. **Audit detail.** `AUDIT_LOG` records table, operation, user, time and
   decision, but not the changed key or before/after values. That would be the
   next audit improvement.
4. **Deployment hardening.** The web app is a local demonstration: local Oracle
   XE, local Next.js, no TLS/reverse proxy, no public-internet hardening.
5. **Plan catalogue.** The source has no price list (941 distinct amounts for the
   same Monthly plan), so `MEMBERSHIP_PLANS` uses a seeded list price and the
   actual paid amount stays in `PAYMENT`.

---

## 11. Source register

All sources were accessed between 22 November and 11 December 2026. Vendor
documentation is for Oracle Database 21c unless stated otherwise.

| ID | Source | Used for |
|---|---|---|
| S-01 | Kaggle, *Indian Gym Engagement & Retention Dataset* — <https://www.kaggle.com/datasets/diyashrivastava12/indian-gym-engagement-and-retention-dataset> | dataset identity, licence, grains (`R-01`) |
| S-02 | Oracle, `CREATE PLUGGABLE DATABASE` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/sqlrf/CREATE-PLUGGABLE-DATABASE.html> | PDB creation and seed clone (`R-05`) |
| S-03 | Oracle, `ALTER PLUGGABLE DATABASE` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/sqlrf/ALTER-PLUGGABLE-DATABASE.html> | open mode and save state (`R-05`) |
| S-04 | Oracle, *SQL*Loader* — <https://docs.oracle.com/en/database/oracle/oracle-database/21/sutil/oracle-sql-loader.html> | control files and staging load (`R-06`) |
| S-05 | Oracle, `CREATE TRIGGER` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/CREATE-TRIGGER-statement.html> | row vs compound triggers, timing points (`R-11`, `R-12`, `R-17`) |
| S-06 | Oracle, `AUTONOMOUS_TRANSACTION` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/AUTONOMOUS_TRANSACTION-pragma.html> | audit survives rollback (`R-13`) |
| S-07 | Oracle, `DBA_ROLE_PRIVS` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/refrn/DBA_ROLE_PRIVS.html> | grant-based admin lookup (`R-14`, `R-23`) |
| S-08 | Oracle, `SESSION_ROLES` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/refrn/SESSION_ROLES.html> | role visibility limitation (`R-14`, `R-23`) |
| S-09 | Oracle, `DBMS_ASSERT` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/arpls/DBMS_ASSERT.html> | identifier validation (`R-16`) |
| S-10 | Oracle, *Database Security Guide* 21c — <https://docs.oracle.com/en/database/oracle/oracle-database/21/dbseg/> | roles and least privilege (`R-15`) |
| S-11 | OWASP, *SQL Injection* — <https://owasp.org/www-community/attacks/SQL_Injection> | injection model and prevention (`R-16`) |
| S-12 | node-oracledb documentation — <https://node-oracledb.readthedocs.io/en/latest/> | thin mode, pooling, binds (`R-19`) |
| S-13 | Next.js documentation — <https://nextjs.org/docs> | Server Components, Server Actions, Route Handlers (`R-20`) |
| S-14 | npm, `server-only` — <https://www.npmjs.com/package/server-only> | preventing client-side imports (`R-20`) |
| S-15 | shadcn/ui documentation — <https://ui.shadcn.com/docs> | accessible UI primitives (`R-21`) |
| S-16 | Recharts — <https://recharts.github.io/> | dashboard charts (`R-21`) |
| S-17 | Oracle, `TO_DATE` — <https://docs.oracle.com/en/database/oracle/oracle-database/21/sqlrf/TO_DATE.html> | explicit date masks and fallback (`R-07`) |
| S-18 | Oracle, *SQL*Plus User's Guide and Reference* — <https://docs.oracle.com/en/database/oracle/oracle-database/21/sqpug/> | `WHENEVER SQLERROR`, script exit status (`R-22`) |

Internal evidence is referenced by path throughout: `data/dataset_card.md`,
`docs/design/normalization.md`, `docs/design/data_dictionary.md`,
`docs/phase6_report.pdf`, `trace/`, `tests/`, and the live PDB.
