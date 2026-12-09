# FitTrack Web — Phase VII innovation

A live Next.js dashboard and payment screen connected to the project PDB
`WED_28924_ELIE_FITTRACK_DB`. Nothing here is mocked: every number, chart and
error message comes from Oracle at request time.

## What it does

| Screen | Path | What it shows |
|---|---|---|
| Dashboard | `/` | 4 KPIs, monthly visits for the top 5 branches, daily attendance, payments by method, denied writes per user per day |
| Record payment | `/payments` | Form that calls `fittrack_api.prc_record_payment`; shows the database's allow/deny answer verbatim |
| Audit log | `/audit` | Live `AUDIT_LOG` rows with result and user filters |
| Health | `/api/health` | PDB name, login user and database name |

The dashboard covers the *Analytics dashboard* option and the payment screen covers
the *User interface* option from the Phase VII brief. Both use one tool, so the two
options are served by a single app.

## Tools

| Tool | Version |
|---|---|
| Next.js (App Router, server components and server actions) | 16.5.1 |
| React | 19.3.1 |
| TypeScript | 7.0.2 |
| Tailwind CSS | 4.3.5 |
| shadcn/ui (CSS-variable theme) | new-york style |
| Recharts | 3.11.3 |
| node-oracledb (thin mode, no Instant Client) | 26.1.0 |
| Oracle Database XE | 21c, PDB `WED_28924_ELIE_FITTRACK_DB` |

## How it connects

The app never logs in as the schema owner. `database/setup/07_phase7_app.sql`
creates two logins:

- `FT_APP` — `FT_EMPLOYEE` plus the read-only `FT_AUDITOR` role, and `EXECUTE` on
  `fittrack_api` and `fn_day_is_locked`. This is the login used in the demo.
- `FT_APP_ADMIN` — `FT_ADMIN`, used only to demonstrate an allowed write when the
  defence falls on a weekday.

Every connection runs `ALTER SESSION SET CURRENT_SCHEMA = ELIE_SHEMA`, so the
app's SQL uses plain table names while all privileges stay those of `FT_APP`.

Connection values live in `.env.local` (git-ignored). `.env.example` holds
placeholders only:

```
ORACLE_USER=ft_app
ORACLE_PASSWORD=<your_password>
ORACLE_CONNECT_STRING=localhost:1521/<your_pdb_service>
ORACLE_SCHEMA=ELIE_SHEMA
```

## How to run

```bash
# 1. Once, as SYSDBA in the PDB, after phase VI. The script prompts for
#    &app_password and &app_admin_password; nothing is stored in the file.
@database/setup/07_phase7_app.sql

# 2. App
cd innovation/fittrack-web
cp .env.example .env.local        # then fill the real password and service name
pnpm install
pnpm dev                          # http://localhost:3000
```

Production check: `pnpm build` (all routes are dynamic; the build never touches
the database).

## Security

- The browser never sees a connection string or password. Oracle access lives in
  server components, server actions and one route handler; `server-only` guards
  `lib/db.ts`.
- Writes go through `fittrack_api.prc_record_payment`. Even a direct
  `INSERT INTO payment` from `FT_APP` is stopped by `TRG_GUARD_PAYMENT`, because
  the rule is a trigger, not app code.
- The audit filters are bound. Typing `x' OR '1'='1` in the user filter is matched
  literally and returns zero rows.
- `FT_APP` has no DDL rights and cannot read `HOLIDAYS` writes or bypass the
  weekday rule; the test scripts in `plsql/tests/` still pass unchanged.

## Screenshots

`innovation/screenshots/` holds the evidence: dashboard, denied payment, audit
log with the denied row, and `/api/health` showing the PDB name.

## Demo order (slide 8)

1. `/api/health` — PDB name and login `FT_APP`.
2. Dashboard — charts match `SELECT COUNT(*)` results in SQL*Plus.
3. `/payments` — submit on a weekday; the database returns
   `ORA-20010 … blocked on <weekday>` and the form shows it.
4. `/audit` — the same attempt appears as `DENIED`, table `PAYMENT`, user `FT_APP`.
5. Filter with `x' OR '1'='1` — zero rows, bind variables hold.
6. Restart with `ORACLE_USER=ft_app_admin` to show an allowed write.
