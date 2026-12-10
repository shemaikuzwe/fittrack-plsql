# FitTrack Gym Operations

**Student:** Ikuzwe Shema Elie · **Student ID:** 28924 · **Group:** Wednesday
**Course:** PL/SQL Database Development · **Database:** Oracle Database XE 21c

FitTrack is an end-to-end gym management database: raw Kaggle CSVs are
normalised into an Oracle schema, loaded through staging tables, wrapped in
PL/SQL business logic, protected by role-based access control and a
weekday/holiday write rule, and exposed through a live Next.js dashboard.

The design question behind the project is simple: **where should the rules
live?** A payment is not recorded by trusting the web form. The form calls a
package; the package validates; a trigger enforces the calendar rule; the
attempt is written to an autonomous audit trail. The application is a client of
the database, not a second source of truth.

---

## Contents

- [At a glance](#at-a-glance)
- [Repository map](#repository-map)
- [Data pipeline](#data-pipeline)
- [Database design](#database-design)
- [PL/SQL layer](#plsql-layer)
- [Security model](#security-model)
- [Innovation: live web application](#innovation-live-web-application)
- [Tests and evidence](#tests-and-evidence)
- [Running the project from scratch](#running-the-project-from-scratch)
- [Documentation index](#documentation-index)
- [Known limits](#known-limits)

---

## At a glance

| Item | Value |
|---|---|
| Pluggable database | `WED_28924_ELIE_FITTRACK_DB` |
| Schema owner | `ELIE_SHEMA` |
| Service | `localhost:1521/wed_28924_elie_fittrack_db` |
| Tablespaces | `FITTRACK_DATA`, `FITTRACK_IDX` |
| Application tables | 9 (`BRANCH`, `MEMBERSHIP_PLANS`, `TRAINERS`, `MEMBER`, `SUBSCRIPTION`, `PAYMENT`, `ATTENDANCE`, `ALERTS`, `AUDIT_LOG`) plus `HOLIDAYS` |
| Loaded rows | 17,500 members · 40 branches · 4 plans · 50 trainers · 45,088 subscriptions · 45,764 payments · 108,744 visits |
| PL/SQL objects | 1 package (`FITTRACK_API`), 6 functions, 5 procedures, 5 guard triggers, 4 analytics queries |
| Security | `FT_EMPLOYEE`, `FT_ADMIN`, `FT_AUDITOR` roles; `FT_APP`, `FT_APP_ADMIN`, `FT_CLERK`, `FT_OUTSIDER` logins |
| Web app | Next.js 16 + React 19 + TypeScript + Tailwind + shadcn/ui + Recharts + node-oracledb |
| Test status | **12 of 12 scripts pass** — [`tests/results/run_2026-12-11_2240/summary.md`](tests/results/run_2026-12-11_2240/summary.md) |

The data is the **Indian Gym Engagement & Retention Dataset** (CC0 1.0,
synthetic). Source: [Kaggle](https://www.kaggle.com/datasets/diyashrivastava12/indian-gym-engagement-and-retention-dataset).
See [`data/dataset_card.md`](data/dataset_card.md) for the full profile.

---

## Repository map

```
.
├── data/
│   ├── raw/               
│   └── dataset_card.md      
├── database/
│   ├── setup/                
│   ├── ddl/                  
│   └── dml/                 
├── plsql/
│   ├── packages/             
│   ├── functions/           
│   ├── procedures/           
│   ├── triggers/             
│   ├── analytics/          
│   ├── 00_install.sql       
│   └── 06_install_phase6.sql 
├── queries/                  
├── trace/                  
├── tests/                   
├── innovation/
│   ├── fittrack-web/        
│   └── screenshots/         
├── screenshots/           
├── docs/
│   ├── proposal/            
│   ├── business_process/    
│   ├── design/              
│   ├── pipeline/           
│   ├── research/            
│   ├── phase6_report.pdf     
│   └── presentation/         
└── README.md
```

---

## Data pipeline

![Data pipeline — raw data to live dashboard](docs/pipeline/data_pipeline.png)

The diagram shows the eight stages; this is what actually happens at each one.

| Stage | What the project does | Where |
|---|---|---|
| **1. Data source** | Five Kaggle CSVs. Three are used: members, subscription renewals and gym check-ins. `checksums.txt` verifies the download. | `data/raw/` |
| **2. Quality and design** | Profile grain, duplicates and missing values; derive the ERD; normalise to 3NF; define PK/FK/CHECK constraints. | `docs/design/` |
| **3. Database** | Create the PDB, the schema owner, `FITTRACK_DATA`/`FITTRACK_IDX` tablespaces, and enable archive logging. | `database/setup/` |
| **4. Clean and load** | Load CSVs as raw text into `STG_MEMBERS`, `STG_SUBSCRIPTIONS`, `STG_ATTENDANCE` with SQL*Loader; trim text, normalise cities, resolve conflicting `city_tier` values by branch, then insert into the target tables. | `database/dml/` |
| **5. Business logic** | `FITTRACK_API` plus standalone functions and procedures for member activity, payment validation, expiry alerts and reporting; bulk `BULK COLLECT`/`FORALL` alert generation. | `plsql/` |
| **6. Security and auditing** | Least-privilege roles, the weekday/public-holiday guard on five tables, and an autonomous `AUDIT_LOG` that records allowed and denied attempts. | `database/ddl/06_phase6_security.sql`, `plsql/functions/05`–`06`, `plsql/procedures/04`–`05`, `plsql/triggers/` |
| **7. Web application** | Server-side Next.js app using `node-oracledb`; credentials stay on the server; writes call the package. | `innovation/fittrack-web/` |
| **8. Live dashboard** | KPIs, branch trends, attendance, payment mix and denied-write analytics, all read live from Oracle. | `innovation/fittrack-web/app/` |

### Data-quality decisions worth knowing

- `city_tier` conflicts inside 28 of 29 cities; the load resolves each branch to
  its dominant tier with a lexical tie-break instead of trusting the row.
- 676 duplicate `renewal_id` values are preserved as separate payment attempts,
  which is why there are more payments (45,764) than subscriptions (45,088).
- `PAYMENT.pay_date` is a documented proxy: the source has no payment date, so
  the subscription start date is used.
- 1,763 members have no visits, 540 have no date of birth, 13,144 visits have no
  checkout time, and 96,099 visits have no trainer because they are not
  personal-training sessions. These are modelled as optional columns, not
  silently fixed.

---

## Database design

- **Logical model:** [`docs/design/erd.png`](docs/design/erd.png)
- **Normalisation walk-through:** [`docs/design/normalization.md`](docs/design/normalization.md)
- **Column-level reference:** [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md)
- **Business process:** [`docs/business_process/BPMN process flow.png`](docs/business_process/BPMN%20process%20flow.png), explained in [`docs/business_process/Member Gym Check-In Process Explanation.pdf`](docs/business_process/Member%20Gym%20Check-In%20Process%20Explanation.pdf)
- **BPMN tool:** Lucidchart — [process link](https://lucid.app/lucidchart/fafc1845-8466-41ff-b07b-a4ee40a9ed88/view)

The schema is in third normal form. Reference tables (`BRANCH`,
`MEMBERSHIP_PLANS`, `TRAINERS`) are separated from transactional tables
(`SUBSCRIPTION`, `PAYMENT`, `ATTENDANCE`); the associative `ATTENDANCE` table
resolves member↔branch and member↔trainer history. Delete rules are explicit:
payments cascade from subscriptions and alerts cascade from members;
`ATTENDANCE` keeps its history by setting the branch and trainer references to
`NULL`; members and subscriptions themselves use `NO ACTION` because they are
referenced by history.

Named constraints, indexes and reporting views live in
`database/ddl/02_constraints.sql`, `03_indexes.sql` and `04_views.sql`
(`VW_MEMBER_ACTIVITY`, `VW_DAILY_ATTENDANCE`, `VW_BRANCH_DIRECTORY`).

---

## PL/SQL layer

Install order is in [`plsql/00_install.sql`](plsql/00_install.sql); behaviour and
design answers are in [`plsql/README.md`](plsql/README.md).

| Object | Contract |
|---|---|
| `FITTRACK_API` package | Groups member, subscription, payment, alert and reporting behaviour so callers use one API. |
| `fn_is_active(member_id)` | `Y` when the member has a subscription whose end date has not passed. |
| `fn_member_visit_count(member_id)` | Number of attendance rows. |
| `fn_subscription_balance(subscription_id)` | Sum of payments recorded for the subscription. |
| `fn_plan_price(plan_id)` | Seeded plan price, with a clear error for an unknown plan. |
| `prc_record_payment(...)` | Validates amount, discount and method; inserts with `SEQ_PAYMENT_ID`; returns the key; **does not commit**. |
| `prc_update_member_goal(...)` | Updates one member's goal and returns the affected-row count; **does not commit**. |
| `prc_expiry_alerts(...)` | Creates missing alerts inside an inclusive day window; **does not commit**. |
| `prc_bulk_expiry_alerts(...)` | `BULK COLLECT` in batches of 500 plus `FORALL`, avoiding one context switch per row. |
| `prc_member_activity_summary(...)` | Ref cursor of visits and total minutes per member for a date range. |

No package routine commits. The caller owns the transaction so a payment, its
related changes and the surrounding unit can succeed or roll back together.
Sequences are non-transactional, so a rolled-back insert can leave a harmless
key gap.

The four analytics queries in `plsql/analytics/` demonstrate `RANK`, `LAG`,
cumulative sums and plan-average comparison. `trace/` contains the SQL trace
experiment comparing row-at-a-time and set-based inserts.

---

## Security model

Phase VI is documented in full in [`docs/phase6_report.pdf`](docs/phase6_report.pdf).

### Roles and logins

| Principal | Privileges | Purpose |
|---|---|---|
| `FT_EMPLOYEE` | CRUD on operational tables; `SELECT` on reference tables and holidays; no `AUDIT_LOG` access | Normal staff work |
| `FT_ADMIN` | `FT_EMPLOYEE` plus calendar/reference maintenance and the weekday bypass | Administrators |
| `FT_AUDITOR` | `SELECT` on `AUDIT_LOG` | Read-only audit access |
| `FT_APP` | `FT_EMPLOYEE` + `FT_AUDITOR`, `EXECUTE` on the API | Login used by the web app and the live demo |
| `FT_APP_ADMIN` | `FT_ADMIN` + `FT_AUDITOR` | Demonstrates an allowed write on a weekday |
| `FT_CLERK` | `FT_EMPLOYEE` only | Privilege test |
| `FT_OUTSIDER` | `CREATE SESSION` only | Proves no object access |

### Weekday and public-holiday rule

`fn_day_is_locked` returns `Y` for Monday–Friday and for any date stored in
`HOLIDAYS`, `N` for a plain Saturday/Sunday. `prc_guard_dml` logs the attempt
and raises `ORA-20010` when the day is blocked. Row-level triggers on `MEMBER`,
`SUBSCRIPTION`, `PAYMENT`, `ALERTS` and the compound trigger on `ATTENDANCE` call
it, so a direct SQL statement is stopped just like an application write.

The `FT_ADMIN` bypass is based on the login's **default role grant** rather than
`SET ROLE`. Oracle does not expose role enablement inside definer-rights
triggers; an earlier `SESSION_ROLES` check silently returned nothing. The
current implementation reads `DBA_ROLE_PRIVS` for `SESSION_USER`; the schema
owner needs the one-off direct grant in
[`database/setup/08_role_lookup_grant.sql`](database/setup/08_role_lookup_grant.sql).
This is covered by `tests/plsql/04_security_tests.sql` and
`tests/plsql/09_employee_denial.sql`.

### Audit trail

`prc_log_attempt` is an autonomous transaction: it commits independently of the
caller. A denied statement rolls back, but its `DENIED` row survives. Every row
stores the table, action, result, session user and timestamp. The web app's
audit screen and `queries/phase6_audit_queries.sql` read the same table.

### SQL injection

`tests/plsql/05_sql_injection_tests.sql` demonstrates three things: string
concatenation is vulnerable, bind variables make the same input return zero
rows, and `DBMS_ASSERT` rejects an invalid identifier. The app's audit filters
are bound, so entering `x' OR '1'='1` is matched literally.

---

## Innovation: live web application

Full details: [`innovation/README.md`](innovation/README.md).

| Screen | Route | What it shows |
|---|---|---|
| Dashboard | `/` | KPIs, branch visit trends, attendance, payment mix |
| Customers | `/customers` | Member list and activity |
| Subscriptions | `/subscriptions` | Plans, dates and status |
| Attendance | `/attendance` | Visit log |
| Analytics | `/analytics` | Branch and member reporting |
| Payments | `/payments` | Form that calls `fittrack_api.prc_record_payment` and shows the database's answer verbatim |
| Audit log | `/audit` | Live `AUDIT_LOG` with result and user filters |
| Health | `/api/health` | PDB name, login user and database name |

The browser never receives a connection string or password. Database access is
confined to server components, server actions and one route handler;
`lib/db.ts` is guarded by `server-only`.

### Demo order

1. `/api/health` — PDB name and login `FT_APP`.
2. Dashboard — numbers match the same queries in SQL*Plus.
3. `/payments` on a weekday — the database returns `ORA-20010 … blocked on
   <weekday>` and the form displays it.
4. `/audit` — the same attempt appears as `DENIED`, table `PAYMENT`, user
   `FT_APP`.
5. Filter the audit log with `x' OR '1'='1` — zero rows; bind variables hold.
6. Restart with `ORACLE_USER=ft_app_admin` to show an allowed write.

### Screenshots

| Evidence | File |
|---|---|
| PDB open and saved state | [`screenshots/01-pdb-open-and-saved-state.png`](screenshots/01-pdb-open-and-saved-state.png) |
| Tablespace query | [`screenshots/02-tablespace-query-no-results.png`](screenshots/02-tablespace-query-no-results.png) |
| Admin user connected | [`screenshots/03-admin-user-connected.png`](screenshots/03-admin-user-connected.png) |
| Phase IV load validation | [`screenshots/04-phase4-validation-results.png`](screenshots/04-phase4-validation-results.png) |
| Injection test | [`screenshots/05-phase6-sqlinjectiontest.png`](screenshots/05-phase6-sqlinjectiontest.png) |
| Security test | [`screenshots/06-phase6-securitytest.png`](screenshots/06-phase6-securitytest.png) |
| Dashboard | [`innovation/screenshots/01-dashboard.png`](innovation/screenshots/01-dashboard.png) |
| Payment denied | [`innovation/screenshots/03-payment-denied.png`](innovation/screenshots/03-payment-denied.png) |
| Audit log | [`innovation/screenshots/04-audit-log.png`](innovation/screenshots/04-audit-log.png) |
| `/api/health` | [`innovation/screenshots/05-pdb-health.png`](innovation/screenshots/05-pdb-health.png) |

---

## Running the project from scratch

### Prerequisites

- Oracle Database XE 21c (or another 19c+ instance) with SYSDBA access
- SQL*Plus and SQL*Loader on `PATH`, or the provided Docker container
- Node.js 20+ and `pnpm` for the web app
- The five CSVs in `data/raw/` (verify with
  `sha256sum -c data/raw/checksums.txt`)

Scripts prompt for passwords; **no password is stored in a committed file**.

### 1. Database and schema (Phase III)

```bash
# 1–2: SYSDBA in the CDB root
sqlplus / as sysdba @database/setup/01_create_pdb.sql
sqlplus / as sysdba @database/setup/02_create_user.sql

# 3: ELIE_SHEMA in the PDB (creates the tablespaces and quotas)
sqlplus elie_shema@localhost:1521/wed_28924_elie_fittrack_db @database/setup/03_tablespaces.sql

# 4: SYSDBA in the CDB root (enables archive logging and restarts the instance)
sqlplus / as sysdba @database/setup/04_archive_log.sql

# 5: ELIE_SHEMA in the PDB (verification)
sqlplus elie_shema@localhost:1521/wed_28924_elie_fittrack_db @database/setup/05_verify.sql
```

### 2. Tables, staging and load (Phase IV)

Connect as `ELIE_SHEMA` to the PDB.

```sql
@database/ddl/01_create_tables.sql
@database/ddl/02_constraints.sql
@database/ddl/03_indexes.sql
@database/ddl/04_views.sql
@database/dml/05_staging_load.sql
```

Load the CSVs from the repository root (the control files reference
`data/raw/...`), then clean and move the data into the target tables:

```bash
sqlldr elie_shema@localhost:1521/wed_28924_elie_fittrack_db control=database/dml/load_members.ctl
sqlldr elie_shema@localhost:1521/wed_28924_elie_fittrack_db control=database/dml/load_subscriptions.ctl
sqlldr elie_shema@localhost:1521/wed_28924_elie_fittrack_db control=database/dml/load_attendance.ctl
```

```sql
@database/dml/06_clean.sql
@database/dml/07_load_tables.sql
@queries/phase4_queries.sql
```

### 3. PL/SQL (Phase V)

```sql
@plsql/00_install.sql
@tests/plsql/03_compile_check.sql
```

### 4. Security and audit (Phase VI)

```sql
-- as SYSDBA in the CDB root: allow the admin-role lookup
@database/setup/08_role_lookup_grant.sql

-- as ELIE_SHEMA
@database/ddl/06_phase6_security.sql
@plsql/06_install_phase6.sql
@database/dml/08_seed_holidays.sql
@database/setup/06_phase6_roles.sql
@queries/phase6_audit_queries.sql
```

### 5. Application logins (Phase VII)

```sql
-- as ELIE_SHEMA; prompts for &app_password and &app_admin_password
@database/setup/07_phase7_app.sql
```

### 6. Run the web app

```bash
cd innovation/fittrack-web
cp .env.example .env.local    # fill the real password and service name
pnpm install
pnpm dev                      # http://localhost:3000
```

`pnpm build` performs a production build; all routes are dynamic, so the build
does not need the database to be running.

---

## Documentation index

| Deliverable | Path |
|---|---|
| Proposal | [`docs/proposal/FitTrack Gym Membership, Payment and Attendance Tracker.pdf`](docs/proposal/FitTrack%20Gym%20Membership,%20Payment%20and%20Attendance%20Tracker.pdf) |
| BPMN process and explanation | [`docs/business_process/`](docs/business_process/) |
| ERD | [`docs/design/erd.png`](docs/design/erd.png) |
| Data dictionary | [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md) |
| Normalisation | [`docs/design/normalization.md`](docs/design/normalization.md) |
| Dataset card | [`data/dataset_card.md`](data/dataset_card.md) |
| Research log | [`docs/research/research_log.md`](docs/research/research_log.md) |
| Data pipeline | [`docs/pipeline/data_pipeline.png`](docs/pipeline/data_pipeline.png) |
| Phase VI security report | [`docs/phase6_report.pdf`](docs/phase6_report.pdf) |
| PL/SQL design answers | [`plsql/README.md`](plsql/README.md) |
| Innovation app | [`innovation/README.md`](innovation/README.md) |
| Test suite | [`tests/README.md`](tests/README.md) |
| Final presentation | [`docs/presentation/GroupWednesday_28924_Ikuzwe_FitTrack_presentation.pptx`](docs/presentation/GroupWednesday_28924_Ikuzwe_FitTrack_presentation.pptx) |

---

## Known limits

- The dataset is synthetic; the project makes no claim about real gyms or
  individuals.
- The weekday rule bypass is based on the default `FT_ADMIN` grant, not on
  `SET ROLE`, because Oracle hides role state inside definer-rights triggers.
- Movable holidays (Eid, Umuganura, Good Friday) change every year and must be
  inserted into `HOLIDAYS`; a missing row means "not a holiday".
