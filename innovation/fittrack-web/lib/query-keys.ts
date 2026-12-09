import type { AuditFilters } from "@/lib/types"

export const keys = {
  dashboard: ["dashboard"] as const,
  audit: ["audit"] as const,
  auditList: (filters: AuditFilters) => ["audit", filters] as const,
  paymentForm: ["payment-form"] as const,
  connection: ["connection"] as const,
}
