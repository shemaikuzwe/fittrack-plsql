export type Kpis = {
  MEMBERS: number
  EXPIRING_7D: number
  VISITS_30D: number
  COLLECTED_30D: number
  DATA_AS_OF: string
}

export type BranchMonth = {
  BRANCH_ID: string
  CITY: string
  MONTH_LABEL: string
  VISIT_COUNT: number
}

export type DailyVisit = {
  DAY_LABEL: string
  VISIT_COUNT: number
  UNIQUE_MEMBERS: number
}

export type PaymentMethod = {
  METHOD: string
  PAYMENTS: number
  TOTAL: number
}

export type DeniedAttempt = {
  DAY_LABEL: string
  CHANGED_BY: string
  ATTEMPTS: number
}

export type SubscriptionOption = {
  SUBSCRIPTION_ID: string
  FULL_NAME: string
  PLAN_ID: string
  END_DATE: string
}

export type AuditRow = {
  LOG_ID: number
  TABLE_NAME: string
  ACTION: string
  RESULT: "ALLOWED" | "DENIED"
  CHANGED_BY: string
  CHANGED_AT: string
  MESSAGE: string | null
}

export type LockState = { TODAY: string; LOCKED: string }

export type ConnectionInfo = { PDB: string; LOGIN_USER: string; DB_NAME: string }

export type AuditFilters = { result: string; user: string; page: number; limit: number }

export type AuditPage = {
  rows: AuditRow[]
  total: number
  page: number
  limit: number
}

export type DashboardPayload = {
  kpis: Kpis
  branches: BranchMonth[]
  daily: DailyVisit[]
  methods: PaymentMethod[]
  denied: DeniedAttempt[]
}

export type PaymentFormPayload = {
  lock: LockState
  subscriptions: SubscriptionOption[]
}

export type PaymentRow = {
  PAYMENT_ID: number
  SUBSCRIPTION_ID: string
  MEMBER_NAME: string
  PAY_DATE: string
  AMOUNT: number
  DISCOUNT_PCT: number
  METHOD: string
}

export type PaymentListFilters = { page: number; limit: number }

export type PaymentPage = {
  rows: PaymentRow[]
  total: number
  page: number
  limit: number
}

export type PaymentInput = {
  subscription: string
  amount: number
  method: string
  discount: number
}

export type SubscriptionRow = {
  SUBSCRIPTION_ID: string
  MEMBER_ID: string
  MEMBER_NAME: string
  PLAN_ID: string
  BILLING_CYCLE: string
  START_DATE: string
  END_DATE: string
  STATUS: string
  RENEWAL_CHANNEL: string
}

export type SubscriptionListFilters = { page: number; limit: number }

export type SubscriptionPage = {
  rows: SubscriptionRow[]
  total: number
  page: number
  limit: number
}

export type CustomerRow = {
  MEMBER_ID: string
  FULL_NAME: string
  BRANCH_ID: string
  CITY: string
  MEMBERSHIP_TIER: string
  PRIMARY_GOAL: string
  JOIN_DATE: string
  STATUS: "Active" | "Inactive"
}

export type CustomerListFilters = { page: number; limit: number }

export type CustomerPage = {
  rows: CustomerRow[]
  total: number
  page: number
  limit: number
}

export const WORKOUT_TYPES = [
  "Cardio",
  "Strength Training",
  "Group Class",
  "Personal Training Session",
] as const

export type AttendanceRow = {
  CHECKIN_ID: string
  MEMBER_ID: string
  MEMBER_NAME: string
  BRANCH_ID: string
  CITY: string
  TRAINER_NAME: string | null
  VISIT_DATE: string
  WORKOUT_TYPE: string
  DURATION_MINUTES: number
  STATUS: "In gym" | "Completed"
}

export type AttendanceFilters = {
  workout: string
  branch: string
  status: string
  date: string
  member: string
  page: number
  limit: number
}

export type AttendancePage = {
  rows: AttendanceRow[]
  total: number
  page: number
  limit: number
}

export type BranchOption = { BRANCH_ID: string; CITY: string }

export type AttendanceOptions = { branches: BranchOption[] }

export const ANALYTICS_RANGES = ["3m", "6m", "12m"] as const

export type AnalyticsRange = (typeof ANALYTICS_RANGES)[number]

export type AnalyticsFilters = { range: AnalyticsRange; branch: string }

export type AnalyticsKpis = {
  RANGE_START: string
  RANGE_END: string
  VISITS: number
  PREV_VISITS: number
  MEMBERS: number
  PREV_MEMBERS: number
  AVG_DURATION: number
  PREV_AVG_DURATION: number
}

export type BranchMomentum = {
  BRANCH_ID: string
  CITY: string
  MONTH_LABEL: string
  VISITS: number
  PRIOR_VISITS: number
  CHANGE_COUNT: number
}

export type WorkoutMix = {
  WORKOUT_TYPE: string
  VISITS: number
  SHARE_PCT: number
}

export type LeaderboardRow = {
  MEMBER_ID: string
  FULL_NAME: string
  BRANCH_ID: string
  CITY: string
  VISITS: number
  MINUTES: number
  VISIT_RANK: number
}

export type PlanVariance = {
  PLAN_ID: string
  BILLING_CYCLE: string
  SUBSCRIPTIONS: number
  AVG_PAID: number
  ABOVE_COUNT: number
  BELOW_COUNT: number
}

export type AnalyticsPayload = {
  kpis: AnalyticsKpis
  momentum: BranchMomentum[]
  workouts: WorkoutMix[]
  leaderboard: LeaderboardRow[]
  variance: PlanVariance[]
}
