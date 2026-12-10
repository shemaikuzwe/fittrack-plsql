import oracledb from "oracledb"
import { query } from "@/lib/db"
import type {
  AnalyticsKpis,
  AttendanceRow,
  AuditRow,
  BranchMonth,
  BranchMomentum,
  BranchOption,
  ConnectionInfo,
  CustomerRow,
  DailyVisit,
  DeniedAttempt,
  Kpis,
  LeaderboardRow,
  LockState,
  PaymentMethod,
  PaymentRow,
  PlanVariance,
  SubscriptionOption,
  SubscriptionRow,
  WorkoutMix,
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

export async function getAuditPage({
  result,
  changedBy,
  page,
  limit,
}: {
  result: string | null
  changedBy: string | null
  page: number
  limit: number
}) {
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

  const [rows, counts] = await Promise.all([
    query<AuditRow>(
      `SELECT log_id, table_name, action, result, changed_by,
              TO_CHAR(changed_at, 'DD Mon YYYY HH24:MI') AS changed_at, message
       FROM audit_log
       ${filter}
       ORDER BY log_id DESC
       OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY`,
      { ...binds, offset: (page - 1) * limit, limit },
    ),
    query<{ TOTAL: number }>(`SELECT COUNT(*) AS total FROM audit_log ${filter}`, binds),
  ])

  return { rows, total: Number(counts[0]?.TOTAL ?? 0) }
}

export async function getSubscriptionPage({
  page,
  limit,
}: {
  page: number
  limit: number
}) {
  const [rows, counts] = await Promise.all([
    query<SubscriptionRow>(
      `SELECT s.subscription_id, s.member_id, m.full_name AS member_name,
              s.plan_id, p.billing_cycle,
              TO_CHAR(s.start_date, 'DD Mon YYYY') AS start_date,
              TO_CHAR(s.end_date, 'DD Mon YYYY') AS end_date,
              s.status, s.renewal_channel
       FROM subscription s
       JOIN member m ON m.member_id = s.member_id
       JOIN membership_plans p ON p.plan_id = s.plan_id
       ORDER BY s.start_date DESC, s.subscription_id DESC
       OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY`,
      { offset: (page - 1) * limit, limit },
    ),
    query<{ TOTAL: number }>(`SELECT COUNT(*) AS total FROM subscription`),
  ])

  return { rows, total: Number(counts[0]?.TOTAL ?? 0) }
}

export async function getPaymentPage({ page, limit }: { page: number; limit: number }) {
  const [rows, counts] = await Promise.all([
    query<PaymentRow>(
      `SELECT p.payment_id, p.subscription_id, m.full_name AS member_name,
              TO_CHAR(p.pay_date, 'DD Mon YYYY') AS pay_date,
              p.amount, p.discount_pct, p.method
       FROM payment p
       JOIN subscription s ON s.subscription_id = p.subscription_id
       JOIN member m ON m.member_id = s.member_id
       ORDER BY p.pay_date DESC, p.payment_id DESC
       OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY`,
      { offset: (page - 1) * limit, limit },
    ),
    query<{ TOTAL: number }>(`SELECT COUNT(*) AS total FROM payment`),
  ])

  return { rows, total: Number(counts[0]?.TOTAL ?? 0) }
}

export async function getCustomerPage({ page, limit }: { page: number; limit: number }) {
  const [rows, counts] = await Promise.all([
    query<CustomerRow>(
      `SELECT m.member_id, m.full_name, m.branch_id, b.city,
              m.membership_tier, m.primary_goal,
              TO_CHAR(m.join_date, 'DD Mon YYYY') AS join_date,
              CASE WHEN EXISTS (
                SELECT 1 FROM subscription s
                WHERE s.member_id = m.member_id AND s.end_date >= TRUNC(SYSDATE)
              ) THEN 'Active' ELSE 'Inactive' END AS status
       FROM member m
       JOIN branch b ON b.branch_id = m.branch_id
       ORDER BY m.join_date DESC, m.member_id DESC
       OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY`,
      { offset: (page - 1) * limit, limit },
    ),
    query<{ TOTAL: number }>(`SELECT COUNT(*) AS total FROM member`),
  ])

  return { rows, total: Number(counts[0]?.TOTAL ?? 0) }
}

export function getBranchOptions() {
  return query<BranchOption>(`
    SELECT branch_id, city
    FROM branch
    ORDER BY city, branch_id`)
}

export async function getAttendancePage({
  workout,
  branch,
  status,
  date,
  member,
  page,
  limit,
}: {
  workout: string | null
  branch: string | null
  status: string | null
  date: string | null
  member: string | null
  page: number
  limit: number
}) {
  const where: string[] = []
  const binds: oracledb.BindParameters = {}
  if (workout) {
    where.push("a.workout_type = :workout")
    binds.workout = workout
  }
  if (branch) {
    where.push("a.branch_id = :branch")
    binds.branch = branch
  }
  if (status === "in") where.push("a.checkout_time IS NULL")
  if (status === "out") where.push("a.checkout_time IS NOT NULL")
  if (date) {
    where.push(
      "a.checkin_time >= TO_DATE(:day, 'YYYY-MM-DD') AND a.checkin_time < TO_DATE(:day, 'YYYY-MM-DD') + 1",
    )
    binds.day = date
  }
  if (member) {
    where.push("UPPER(m.full_name) LIKE '%' || UPPER(:member) || '%'")
    binds.member = member
  }
  const filter = where.length > 0 ? `WHERE ${where.join(" AND ")}` : ""

  const [rows, counts] = await Promise.all([
    query<AttendanceRow>(
      `SELECT a.checkin_id, a.member_id, m.full_name AS member_name,
              a.branch_id, b.city, t.full_name AS trainer_name,
              TO_CHAR(a.checkin_time, 'DD Mon YYYY') AS visit_date,
              a.workout_type, a.duration_minutes,
              CASE WHEN a.checkout_time IS NULL THEN 'In gym' ELSE 'Completed' END AS status
       FROM attendance a
       JOIN member m ON m.member_id = a.member_id
       JOIN branch b ON b.branch_id = a.branch_id
       LEFT JOIN trainers t ON t.trainer_id = a.trainer_id
       ${filter}
       ORDER BY a.checkin_time DESC, a.checkin_id DESC
       OFFSET :offset ROWS FETCH NEXT :limit ROWS ONLY`,
      { ...binds, offset: (page - 1) * limit, limit },
    ),
    query<{ TOTAL: number }>(
      `SELECT COUNT(*) AS total
       FROM attendance a
       JOIN member m ON m.member_id = a.member_id
       ${filter}`,
      binds,
    ),
  ])

  return { rows, total: Number(counts[0]?.TOTAL ?? 0) }
}

export function getAnalyticsKpis({
  months,
  branch,
}: {
  months: number
  branch: string | null
}) {
  const branchFilter = branch ? "AND a.branch_id = :branch" : ""

  return query<AnalyticsKpis>(
    `WITH anchor AS (
       SELECT TRUNC(MAX(checkin_time), 'MM') AS end_date FROM attendance
     ),
     bounds AS (
       SELECT ADD_MONTHS(end_date, -1) AS month_start,
              ADD_MONTHS(end_date, -:months) AS range_start,
              ADD_MONTHS(end_date, -:months * 2) AS prev_start,
              end_date
       FROM anchor
     )
     SELECT TO_CHAR(b.range_start, 'DD Mon YYYY') AS range_start,
            TO_CHAR(b.end_date - 1, 'DD Mon YYYY') AS range_end,
            COUNT(CASE WHEN a.checkin_time >= b.range_start THEN 1 END) AS visits,
            COUNT(CASE WHEN a.checkin_time < b.range_start THEN 1 END) AS prev_visits,
            COUNT(DISTINCT CASE WHEN a.checkin_time >= b.range_start
                               THEN a.member_id END) AS members,
            COUNT(DISTINCT CASE WHEN a.checkin_time < b.range_start
                               THEN a.member_id END) AS prev_members,
            NVL(ROUND(AVG(CASE WHEN a.checkin_time >= b.range_start
                              THEN a.duration_minutes END), 1), 0) AS avg_duration,
            NVL(ROUND(AVG(CASE WHEN a.checkin_time < b.range_start
                              THEN a.duration_minutes END), 1), 0) AS prev_avg_duration
     FROM bounds b
     LEFT JOIN attendance a
       ON a.checkin_time >= b.prev_start
      AND a.checkin_time < b.end_date
      ${branchFilter}
     GROUP BY b.range_start, b.end_date`,
    branch ? { months, branch } : { months },
  )
}

export function getBranchMomentum({ branch }: { branch: string | null }) {
  const branchFilter = branch ? "AND a.branch_id = :branch" : ""

  return query<BranchMomentum>(
    `WITH anchor AS (
       SELECT TRUNC(MAX(checkin_time), 'MM') AS end_date FROM attendance
     ),
     bounds AS (
       SELECT ADD_MONTHS(end_date, -1) AS month_start FROM anchor
     ),
     monthly AS (
       SELECT a.branch_id,
              TRUNC(CAST(a.checkin_time AS DATE), 'MM') AS month_start,
              COUNT(*) AS visits
       FROM attendance a CROSS JOIN anchor
       WHERE a.checkin_time >= ADD_MONTHS(anchor.end_date, -2)
         AND a.checkin_time < anchor.end_date
         ${branchFilter}
       GROUP BY a.branch_id, TRUNC(CAST(a.checkin_time AS DATE), 'MM')
     ),
     compared AS (
       SELECT branch_id, month_start, visits,
              LAG(visits) OVER (PARTITION BY branch_id ORDER BY month_start) AS prior_visits
       FROM monthly
     )
     SELECT c.branch_id, b.city,
            TO_CHAR(c.month_start, 'Mon YYYY') AS month_label,
            c.visits,
            NVL(c.prior_visits, 0) AS prior_visits,
            c.visits - NVL(c.prior_visits, 0) AS change_count
     FROM compared c
     JOIN branch b ON b.branch_id = c.branch_id
     CROSS JOIN bounds
     WHERE c.month_start = bounds.month_start
     ORDER BY ABS(c.visits - NVL(c.prior_visits, 0)) DESC
     FETCH FIRST 8 ROWS ONLY`,
    branch ? { branch } : {},
  )
}

export function getWorkoutMix({
  months,
  branch,
}: {
  months: number
  branch: string | null
}) {
  const branchFilter = branch ? "AND a.branch_id = :branch" : ""

  return query<WorkoutMix>(
    `WITH anchor AS (
       SELECT TRUNC(MAX(checkin_time), 'MM') AS end_date FROM attendance
     )
     SELECT a.workout_type,
            COUNT(*) AS visits,
            ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (), 1) AS share_pct
     FROM attendance a CROSS JOIN anchor
     WHERE a.checkin_time >= ADD_MONTHS(anchor.end_date, -:months)
       AND a.checkin_time < anchor.end_date
       ${branchFilter}
     GROUP BY a.workout_type
     ORDER BY visits DESC`,
    branch ? { months, branch } : { months },
  )
}

export function getTopMembers({
  months,
  branch,
}: {
  months: number
  branch: string | null
}) {
  const branchFilter = branch ? "AND a.branch_id = :branch" : ""

  return query<LeaderboardRow>(
    `WITH anchor AS (
       SELECT TRUNC(MAX(checkin_time), 'MM') AS end_date FROM attendance
     ),
     ranked AS (
       SELECT a.member_id, m.full_name, a.branch_id, b.city,
              COUNT(*) AS visits,
              NVL(SUM(a.duration_minutes), 0) AS minutes,
              RANK() OVER (
                ORDER BY COUNT(*) DESC, NVL(SUM(a.duration_minutes), 0) DESC
              ) AS visit_rank
       FROM attendance a
       JOIN member m ON m.member_id = a.member_id
       JOIN branch b ON b.branch_id = a.branch_id
       CROSS JOIN anchor
       WHERE a.checkin_time >= ADD_MONTHS(anchor.end_date, -:months)
         AND a.checkin_time < anchor.end_date
         ${branchFilter}
       GROUP BY a.member_id, m.full_name, a.branch_id, b.city
     )
     SELECT * FROM ranked
     WHERE visit_rank <= 10
     ORDER BY visit_rank, full_name`,
    branch ? { months, branch } : { months },
  )
}

export function getPlanVariance({ branch }: { branch: string | null }) {
  const branchFilter = branch ? "WHERE m.branch_id = :branch" : ""

  return query<PlanVariance>(
    `WITH subscription_totals AS (
       SELECT s.subscription_id, s.plan_id, SUM(p.amount) AS total_paid
       FROM subscription s
       JOIN payment p ON p.subscription_id = s.subscription_id
       JOIN member m ON m.member_id = s.member_id
       ${branchFilter}
       GROUP BY s.subscription_id, s.plan_id
     ),
     plan_totals AS (
       SELECT t.plan_id, mp.billing_cycle,
              COUNT(*) AS subscriptions, AVG(t.total_paid) AS avg_paid
       FROM subscription_totals t
       JOIN membership_plans mp ON mp.plan_id = t.plan_id
       GROUP BY t.plan_id, mp.billing_cycle
     )
     SELECT pt.plan_id, pt.billing_cycle, pt.subscriptions,
            ROUND(pt.avg_paid, 2) AS avg_paid,
            COUNT(CASE WHEN st.total_paid >= pt.avg_paid THEN 1 END) AS above_count,
            COUNT(CASE WHEN st.total_paid < pt.avg_paid THEN 1 END) AS below_count
     FROM plan_totals pt
     JOIN subscription_totals st ON st.plan_id = pt.plan_id
     GROUP BY pt.plan_id, pt.billing_cycle, pt.subscriptions, pt.avg_paid
     ORDER BY pt.avg_paid DESC`,
    branch ? { branch } : {},
  )
}
