import type { BranchMonth, DailyVisit, DeniedAttempt } from "@/lib/types"

export function formatNumber(value: number) {
  return new Intl.NumberFormat("en-IN").format(value)
}

export function formatMoney(value: number) {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    notation: "compact",
    maximumFractionDigits: 1,
  }).format(value)
}

export function formatCurrency(value: number) {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 2,
  }).format(value)
}

export type Series = { key: string; name: string }

export function toMonthlyVisits(rows: BranchMonth[]) {
  const series = new Map<string, string>()
  const months = new Map<string, Record<string, string | number>>()

  for (const row of rows) {
    series.set(row.BRANCH_ID, `${row.CITY} (${row.BRANCH_ID})`)
    const point = months.get(row.MONTH_LABEL) ?? { month: row.MONTH_LABEL }
    point[row.BRANCH_ID] = row.VISIT_COUNT
    months.set(row.MONTH_LABEL, point)
  }

  return {
    data: [...months.values()],
    series: [...series].map(([key, name]) => ({ key, name })),
  }
}

export function toDailyVisits(rows: DailyVisit[]) {
  return rows.map((row) => ({
    day: row.DAY_LABEL,
    visits: row.VISIT_COUNT,
    members: row.UNIQUE_MEMBERS,
  }))
}

export function toDeniedAttempts(rows: DeniedAttempt[]) {
  const users = new Set<string>()
  const days = new Map<string, Record<string, string | number>>()

  for (const row of rows) {
    users.add(row.CHANGED_BY)
    const point = days.get(row.DAY_LABEL) ?? { day: row.DAY_LABEL }
    point[row.CHANGED_BY] = row.ATTEMPTS
    days.set(row.DAY_LABEL, point)
  }

  return {
    data: [...days.values()],
    series: [...users].map((user) => ({ key: user, name: user })),
  }
}
