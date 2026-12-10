import type {
  AnalyticsFilters,
  AttendanceFilters,
  AuditFilters,
  CustomerListFilters,
  PaymentListFilters,
  SubscriptionListFilters,
} from "@/lib/types"

export const keys = {
  dashboard: ["dashboard"] as const,
  audit: ["audit"] as const,
  auditList: (filters: AuditFilters) => ["audit", filters] as const,
  payments: ["payments"] as const,
  paymentList: (filters: PaymentListFilters) => ["payments", filters] as const,
  subscriptionList: (filters: SubscriptionListFilters) => ["subscriptions", filters] as const,
  customerList: (filters: CustomerListFilters) => ["customers", filters] as const,
  attendanceList: (filters: AttendanceFilters) => ["attendance", filters] as const,
  analytics: (filters: AnalyticsFilters) => ["analytics", filters] as const,
  attendanceOptions: ["attendance-options"] as const,
  paymentForm: ["payment-form"] as const,
  connection: ["connection"] as const,
}
