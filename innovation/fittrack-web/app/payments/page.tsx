"use client"

import { useQuery } from "@tanstack/react-query"
import { Skeleton } from "@/components/ui/skeleton"
import { ErrorNotice } from "@/components/error-notice"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { PaymentFormPayload } from "@/lib/types"
import { PaymentForm } from "./payment-form"

function usePaymentForm() {
  return useQuery({
    queryKey: keys.paymentForm,
    queryFn: () => fetchJson<PaymentFormPayload>("/api/payments"),
  })
}

export default function PaymentsPage() {
  const { data, isError, error, refetch } = usePaymentForm()

  let content: React.ReactNode
  if (!data && isError) {
    content = <ErrorNotice message={error.message} onRetry={() => refetch()} />
  } else if (!data) {
    content = <PaymentsSkeleton />
  } else {
    content = <PaymentPanel data={data} />
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Record a payment</h1>
        <p className="text-muted-foreground text-sm">
          The app calls fittrack_api.prc_record_payment; it never inserts directly.
        </p>
      </div>
      {content}
    </div>
  )
}

function PaymentPanel({ data }: { data: PaymentFormPayload }) {
  const locked = data.lock.LOCKED === "Y"

  return (
    <div className="space-y-6">
      <div
        className={
          locked
            ? "border-destructive/30 bg-destructive/10 rounded-md border p-3 text-sm"
            : "rounded-md border border-emerald-600/30 bg-emerald-600/10 p-3 text-sm"
        }
      >
        <span className="font-medium">{data.lock.TODAY}</span> ·{" "}
        {locked
          ? "Today is a weekday or public holiday. The Phase VI guard triggers will deny this write and record the attempt."
          : "Today is a weekend and not a public holiday. The guard triggers allow this write."}
      </div>

      <PaymentForm subscriptions={data.subscriptions} />
    </div>
  )
}

function PaymentsSkeleton() {
  return (
    <div className="space-y-6" aria-busy="true">
      <Skeleton className="h-11 rounded-md" />
      <div className="grid max-w-xl gap-5">
        <div className="grid gap-2">
          <Skeleton className="h-4 w-24" />
          <Skeleton className="h-9 rounded-md" />
        </div>
        <div className="grid gap-4 sm:grid-cols-2">
          <div className="grid gap-2">
            <Skeleton className="h-4 w-28" />
            <Skeleton className="h-9 rounded-md" />
          </div>
          <div className="grid gap-2">
            <Skeleton className="h-4 w-20" />
            <Skeleton className="h-9 rounded-md" />
          </div>
        </div>
        <div className="grid gap-2">
          <Skeleton className="h-4 w-16" />
          <Skeleton className="h-9 rounded-md" />
        </div>
        <Skeleton className="h-9 w-40 rounded-md" />
      </div>
    </div>
  )
}
