# FitTrack Gym Operations — Phase V PL/SQL

Student: Ikuzwe Shema Elie · Student ID: 28924 · Group: Wednesday

## Run order

Connect to the Phase IV PDB as the project schema owner, then run from this directory:

```sql
@00_install.sql
@tests/03_compile_check.sql
@tests/01_package_tests.sql
@tests/02_expiry_alert_tests.sql
@analytics/01_member_visit_ranking.sql
@analytics/02_branch_monthly_comparison.sql
@analytics/03_member_running_minutes.sql
@analytics/04_subscription_payment_comparison.sql
```

The Phase IV tables and sequences (`SEQ_PAYMENT_ID`, `SEQ_ALERT_ID`) must exist. The package is installed before the standalone functions and procedures that use its shared logic. Parameters use `%TYPE` where they correspond to table columns. Inspect `SHOW ERRORS` output and `USER_ERRORS` after installation.

## Program units

| Unit | Purpose and contract |
|---|---|
| `fn_is_active(member_id)` | Returns `Y` if the member has an active subscription, otherwise `N`. |
| `fn_member_visit_count(member_id)` | Counts attendance rows for a member. |
| `fn_subscription_balance(subscription_id)` | Returns the sum of payments recorded for the subscription (not an outstanding debt calculation). |
| `fn_plan_price(plan_id)` | Looks up seeded `MEMBERSHIP_PLANS.list_price`; missing plan raises a clear application error. |
| `prc_record_payment(...)` | Validates values, inserts a payment using `SEQ_PAYMENT_ID`, returns the generated key via OUT. Does not commit. |
| `prc_update_member_goal(...)` | Updates one member's primary goal; OUT reports affected rows; missing member is an error. Does not commit. |
| `prc_expiry_alerts(as_of, days_ahead, count)` | Creates missing alerts for subscriptions expiring within the inclusive calendar-day window. Does not commit. |
| `prc_member_activity_summary(from, to, rows)` | Opens a ref cursor with each member's visit count and total minutes in the inclusive date range. |
| `prc_bulk_expiry_alerts(...)` | Equivalent alert operation using an explicit cursor, `BULK COLLECT` in batches of 500 and `FORALL` inserts. |

`procedures/` and `functions/` contain the assignment's standalone, individually installable objects. `FITTRACK_API` groups related member, subscription, payment, alert and reporting behavior. The standalone payment, expiry-alert, visit-count and payment-total routines delegate to the package to avoid duplicating those rules; the member-goal procedure, member activity check, and plan-price function are independently implemented. The package's explicit-cursor bulk implementation remains private to its body.

## Design answers

1. **Why put these operations in the database?** The main performance case is expiry-alert generation: the database can find expiring subscriptions and insert alerts where the data already lives, instead of sending many rows to an application and making a separate database request for each alert. The explicit-cursor version uses `BULK COLLECT` and `FORALL` to reduce PL/SQL-to-SQL context switches for that batch.

2. **Column type or size changes:** Public parameters and local variables use `%TYPE` wherever they correspond to a table column, including OUT keys. This avoids hard-coding current `VARCHAR2` widths and numeric precision. Cursor results are anchored to their query output.

3. **Errors and user messages:** Each routine handles expected conditions explicitly (no plan, invalid amount/discount/method, invalid range, missing member). Unexpected Oracle errors are wrapped with a stable application error and the original `SQLERRM`; the original code remains available as message text. No error is silently swallowed.

4. **Commit placement:** No package routine commits. The calling program owns the transaction because it may need to combine a payment, related work, and audit/application actions into one unit. On error the caller can roll back the whole unit. The tests use savepoints to demonstrate that successful DML can be rolled back; sequences are nontransactional, so rolled-back inserts can leave harmless key gaps.

5. **Window analyses:** `01` ranks members by annual visits (`RANK`); ties share ranks. `02` compares a branch's monthly visits with its prior available month (`LAG`); absent months are not synthesized. `03` calculates each member's cumulative workout minutes ordered by visit timestamp and ID. `04` compares subscription payment totals with the average for that plan. These answer frequency, trend, personal progress, and plan-level payment questions respectively.
6. **Compilation proof:** Run `00_install.sql`, then `tests/03_compile_check.sql`. It reports object status and any rows in `USER_ERRORS`. Successful installation requires `FITTRACK_API` specification and body status to be `VALID` and no compiler errors.
7. **Naming convention:** Package `FITTRACK_API`; procedures `PRC_`; functions `FN_`; parameters `P_`; locals `L_`; explicit cursor `C_`; collection types `T_`; constants `C_`; SQL objects remain uppercase as in the existing DDL. Errors use the package's `-20000` application-error range. Names identify purpose and object kind.

## Testing and transaction behavior

`tests/01_package_tests.sql` checks normal function results against direct SQL, normal procedure calls, OUT values, invalid amount, missing plan, and negative alert interval. Its data changes are rolled back to a savepoint. `tests/02_expiry_alert_tests.sql` checks zero-day/no-expiry edge behavior for both row-at-a-time and bulk operations and verifies rollback preserves the alert count. Run tests in a disposable project schema or with the Phase IV data loaded. Since the package deliberately does not commit, the caller/test script controls persistence.

The bulk implementation processes at most 500 source records per fetch and uses one `FORALL` insert per batch, avoiding one SQL context switch per row. Its simple all-or-nothing transaction behavior is intentional; the caller rolls back if the call raises.
