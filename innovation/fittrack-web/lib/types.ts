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

export type AuditFilters = { result: string; user: string }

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

export type PaymentInput = {
  subscription: string
  amount: number
  method: string
  discount: number
}
