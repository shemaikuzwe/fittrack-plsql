"use client"

import { useState } from "react"
import { useQuery } from "@tanstack/react-query"
import { PlusIcon } from "lucide-react"
import { ErrorNotice } from "@/components/error-notice"
import { Button } from "@/components/ui/button"
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog"
import { Skeleton } from "@/components/ui/skeleton"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { PaymentFormPayload } from "@/lib/types"
import { PaymentForm } from "./payment-form"

function usePaymentForm(open: boolean) {
  return useQuery({
    queryKey: keys.paymentForm,
    queryFn: () => fetchJson<PaymentFormPayload>("/api/payments/options"),
    enabled: open,
  })
}

export function PaymentDialog() {
  const [open, setOpen] = useState(false)
  const { data, isError, error, refetch } = usePaymentForm(open)

  let content: React.ReactNode
  if (!data && isError) {
    content = <ErrorNotice message={error.message} onRetry={() => refetch()} />
  } else if (!data) {
    content = <PaymentFormSkeleton />
  } else {
    content = <PaymentPanel data={data} />
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button>
          <PlusIcon />
          Record payment
        </Button>
      </DialogTrigger>
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-xl">
        <DialogHeader>
          <DialogTitle>Record a payment</DialogTitle>
          <DialogDescription>
            Payments are validated and written through the PL/SQL guard triggers.
          </DialogDescription>
        </DialogHeader>
        {content}
      </DialogContent>
    </Dialog>
  )
}

function PaymentPanel({ data }: { data: PaymentFormPayload }) {
  const locked = data.lock.LOCKED === "Y"

  return (
    <div className="space-y-5">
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

function PaymentFormSkeleton() {
  return (
    <div className="space-y-5" aria-busy="true">
      <Skeleton className="h-12 rounded-md" />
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
  )
}
