"use client"

import { useMutation, useQueryClient } from "@tanstack/react-query"
import { Button } from "@/components/ui/button"
import { Input, Select } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { ApiError, fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { PaymentInput, SubscriptionOption } from "@/lib/types"

const methods = ["UPI", "Debit Card", "Credit Card", "Net Banking", "Cash"]

function useRecordPayment() {
  const queryClient = useQueryClient()

  return useMutation({
    mutationFn: (input: PaymentInput) =>
      fetchJson<{ paymentId: number }>("/api/payments", { method: "POST", body: input }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: keys.dashboard })
      queryClient.invalidateQueries({ queryKey: keys.audit })
      queryClient.invalidateQueries({ queryKey: keys.payments })
    },
    onError: () => {
      // denied writes still land in AUDIT_LOG
      queryClient.invalidateQueries({ queryKey: keys.audit })
    },
  })
}

export function PaymentForm({ subscriptions }: { subscriptions: SubscriptionOption[] }) {
  const mutation = useRecordPayment()

  function recordPayment(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    mutation.mutate({
      subscription: String(form.get("subscription") ?? ""),
      amount: Number(form.get("amount")),
      method: String(form.get("method") ?? ""),
      discount: Number(form.get("discount") ?? 0),
    })
  }

  const denied = mutation.error instanceof ApiError && mutation.error.status === 409

  return (
    <form onSubmit={recordPayment} className="grid max-w-xl gap-5">
      <div className="grid gap-2">
        <Label htmlFor="subscription">Subscription</Label>
        <Select
          id="subscription"
          name="subscription"
          required
          defaultValue={subscriptions[0]?.SUBSCRIPTION_ID}
        >
          {subscriptions.map((subscription) => (
            <option key={subscription.SUBSCRIPTION_ID} value={subscription.SUBSCRIPTION_ID}>
              {subscription.SUBSCRIPTION_ID} · {subscription.FULL_NAME} · ends{" "}
              {subscription.END_DATE}
            </option>
          ))}
        </Select>
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <div className="grid gap-2">
          <Label htmlFor="amount">Amount (INR)</Label>
          <Input
            id="amount"
            name="amount"
            type="number"
            min="1"
            step="0.01"
            defaultValue="5000"
            required
          />
        </div>
        <div className="grid gap-2">
          <Label htmlFor="discount">Discount %</Label>
          <Input
            id="discount"
            name="discount"
            type="number"
            min="0"
            max="100"
            step="0.01"
            defaultValue="0"
            required
          />
        </div>
      </div>

      <div className="grid gap-2">
        <Label htmlFor="method">Method</Label>
        <Select id="method" name="method" defaultValue="UPI">
          {methods.map((method) => (
            <option key={method}>{method}</option>
          ))}
        </Select>
      </div>

      <Button type="submit" disabled={mutation.isPending} className="w-fit">
        {mutation.isPending ? "Sending to PL/SQL…" : "Record payment"}
      </Button>

      {mutation.isSuccess && (
        <div
          role="status"
          className="rounded-md border border-emerald-600/30 bg-emerald-600/10 p-3 text-sm"
        >
          <p className="font-medium">Payment #{mutation.data.paymentId} recorded</p>
          <p className="text-muted-foreground mt-1 font-mono text-xs break-words">
            Recorded by fittrack_api.prc_record_payment.
          </p>
        </div>
      )}

      {mutation.isError && (
        <div
          role="status"
          className="border-destructive/30 bg-destructive/10 rounded-md border p-3 text-sm"
        >
          <p className="font-medium">
            {denied ? "The database refused this write" : "The payment could not be recorded"}
          </p>
          <p className="text-muted-foreground mt-1 font-mono text-xs break-words">
            {mutation.error.message}
          </p>
        </div>
      )}
    </form>
  )
}
