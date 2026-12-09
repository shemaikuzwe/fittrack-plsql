import oracledb from "oracledb"
import { query } from "@/lib/db"
import type {
  AuditRow,
  BranchMonth,
  ConnectionInfo,
  DailyVisit,
  DeniedAttempt,
  Kpis,
  LockState,
  PaymentMethod,
  SubscriptionOption,
} from "@/lib/types"

export function getKpis() {
  return query<Kpis>(`
    SELECT
      (SELECT COUNT(*) FROM member) AS members,
      (SELECT COUNT(*) FROM subscription
        WHERE end_date BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + 7) AS expiring_7d,
      (SELECT COUNT(*) FROM attendance
        WHERE checkin_time >= (SELECT MAX(checkin_time) FROM attendance) - 30) AS visits_30d,
      (SELECT NVL(SUM(amount), 0) FROM payment
        WHERE pay_date >= (SELECT MAX(pay_date) FROM payment) - 30) AS collected_30d,
      (SELECT TO_CHAR(MAX(checkin_time), 'DD Mon YYYY') FROM attendance) AS data_as_of
    FROM dual`)
}

export function getBranchVisits() {
  return query<BranchMonth>(`
    WITH recent AS (
      SELECT branch_id, COUNT(*) AS visits
      FROM attendance
      WHERE checkin_time >= (SELECT MAX(checkin_time) FROM attendance) - 365
      GROUP BY branch_id
    ),
    top_branches AS (
      SELECT branch_id FROM (
        SELECT branch_id FROM recent ORDER BY visits DESC
      ) WHERE ROWNUM <= 5
    )
    SELECT a.branch_id, b.city,
           TO_CHAR(TRUNC(CAST(a.checkin_time AS DATE), 'MM'), 'Mon YY') AS month_label,
           COUNT(*) AS visit_count
    FROM attendance a
    JOIN top_branches t ON t.branch_id = a.branch_id
    JOIN branch b ON b.branch_id = a.branch_id
    WHERE a.checkin_time >= ADD_MONTHS(
      (SELECT TRUNC(MAX(checkin_time), 'MM') FROM attendance), -11)
    GROUP BY a.branch_id, b.city, TRUNC(CAST(a.checkin_time AS DATE), 'MM')
    ORDER BY TRUNC(CAST(a.checkin_time AS DATE), 'MM'), a.branch_id`)
}

export function getDailyVisits() {
  return query<DailyVisit>(`
    SELECT TO_CHAR(attendance_day, 'DD Mon') AS day_label, visit_count, unique_members
    FROM vw_daily_attendance
    WHERE attendance_day >= ADD_MONTHS((SELECT TRUNC(MAX(checkin_time), 'MM') FROM attendance), -2)
      AND attendance_day < (SELECT TRUNC(MAX(checkin_time), 'MM') FROM attendance)
    ORDER BY attendance_day`)
}

export function getPaymentMethods() {
  return query<PaymentMethod>(`
    SELECT method, COUNT(*) AS payments, SUM(amount) AS total
    FROM payment
    WHERE pay_date >= ADD_MONTHS((SELECT TRUNC(MAX(pay_date), 'MM') FROM payment), -11)
    GROUP BY method
    ORDER BY total DESC`)
}

export function getDeniedAttempts() {
  return query<DeniedAttempt>(`
    SELECT TO_CHAR(TRUNC(changed_at), 'DD Mon') AS day_label,
           changed_by, COUNT(*) AS attempts
    FROM audit_log
    WHERE result = 'DENIED'
    GROUP BY TRUNC(changed_at), changed_by
    ORDER BY TRUNC(changed_at)`)
}

export function getSubscriptionOptions() {
  return query<SubscriptionOption>(`
    SELECT * FROM (
      SELECT s.subscription_id, m.full_name, s.plan_id,
             TO_CHAR(s.end_date, 'DD Mon YYYY') AS end_date
      FROM subscription s
      JOIN member m ON m.member_id = s.member_id
      WHERE s.end_date >= TRUNC(SYSDATE)
      ORDER BY s.end_date
    ) WHERE ROWNUM <= 40`)
}

export function getLockState() {
  return query<LockState>(`
    SELECT TO_CHAR(SYSDATE, 'FMDay DD Mon YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') AS today,
           fn_day_is_locked(SYSDATE) AS locked
    FROM dual`)
}

export function getConnectionInfo() {
  return query<ConnectionInfo>(`
    SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb,
           SYS_CONTEXT('USERENV', 'SESSION_USER') AS login_user,
           SYS_CONTEXT('USERENV', 'DB_NAME') AS db_name
    FROM dual`)
}

export async function getAuditRows(result: string | null, changedBy: string | null) {
  const where: string[] = []
  const binds: oracledb.BindParameters = {}
  if (result) {
    where.push("result = :result")
    binds.result = result
  }
  if (changedBy) {
    where.push("UPPER(changed_by) LIKE '%' || UPPER(:changed_by) || '%'")
    binds.changed_by = changedBy
  }
  const filter = where.length > 0 ? `WHERE ${where.join(" AND ")}` : ""
  return query<AuditRow>(
    `SELECT log_id, table_name, action, result, changed_by,
            TO_CHAR(changed_at, 'DD Mon YYYY HH24:MI') AS changed_at, message
     FROM audit_log
     ${filter}
     ORDER BY log_id DESC
     FETCH FIRST 100 ROWS ONLY`,
    binds,
  )
}
