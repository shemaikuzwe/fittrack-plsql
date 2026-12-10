"use client"

import { useState } from "react"
import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { DataTable, type DataTableColumn } from "@/components/data-table"
import { DataTablePagination } from "@/components/data-table-pagination"
import { ErrorNotice } from "@/components/error-notice"
import { Badge } from "@/components/ui/badge"
import { fetchJson } from "@/lib/api-client"
import { formatCurrency } from "@/lib/format"
import { keys } from "@/lib/query-keys"
import type { PaymentListFilters, PaymentPage, PaymentRow } from "@/lib/types"
import { PaymentDialog } from "./payment-dialog"

const paymentColumns: DataTableColumn<PaymentRow>[] = [
  {
    id: "payment_id",
    header: "Payment ID",
    cell: (row) => <span className="font-mono text-xs">#{row.PAYMENT_ID}</span>,
  },
  {
    id: "member",
    header: "Member",
    cell: (row) => (
      <div>
        <p className="font-medium">{row.MEMBER_NAME}</p>
        <p className="text-muted-foreground font-mono text-xs">{row.SUBSCRIPTION_ID}</p>
      </div>
    ),
  },
  {
    id: "pay_date",
    header: "Pay date",
    cell: (row) => <span className="font-mono text-xs whitespace-nowrap">{row.PAY_DATE}</span>,
  },
  {
    id: "amount",
    header: "Amount",
    cell: (row) => (
      <span className="font-medium whitespace-nowrap">{formatCurrency(row.AMOUNT)}</span>
    ),
  },
  {
    id: "discount",
    header: "Discount",
    cell: (row) => <span className="text-muted-foreground text-xs">{row.DISCOUNT_PCT}%</span>,
  },
  {
    id: "method",
    header: "Method",
    cell: (row) => <Badge variant="secondary">{row.METHOD}</Badge>,
  },
]

function usePayments(filters: PaymentListFilters) {
  return useQuery({
    queryKey: keys.paymentList(filters),
    queryFn: () => {
      const params = new URLSearchParams({
        page: String(filters.page),
        limit: String(filters.limit),
      })
      return fetchJson<PaymentPage>(`/api/payments?${params.toString()}`)
    },
    placeholderData: keepPreviousData,
  })
}

export default function PaymentsPage() {
  const [page, setPage] = useState(1)
  const [limit, setLimit] = useState(15)
  const { data, isError, error, refetch } = usePayments({ page, limit })

  function handlePageSizeChange(size: number) {
    setLimit(size)
    setPage(1)
  }

  let content: React.ReactNode
  if (!data && isError) {
    content = <ErrorNotice message={error.message} onRetry={() => refetch()} />
  } else {
    content = (
      <DataTable
        columns={paymentColumns}
        data={data?.rows ?? []}
        rowKey={(row) => row.PAYMENT_ID}
        actions={<PaymentDialog />}
        loading={!data}
        emptyState="No payments recorded yet."
        footer={
          data ? (
            <DataTablePagination
              page={page}
              pageSize={limit}
              total={data.total}
              onPageChange={setPage}
              onPageSizeChange={handlePageSizeChange}
            />
          ) : null
        }
      />
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Payments</h1>
        <p className="text-muted-foreground text-sm">
          Payments recorded against subscriptions, newest first.
        </p>
      </div>

      {content}
    </div>
  )
}
