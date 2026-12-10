"use client"

import { useState } from "react"
import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { DataTable, type DataTableColumn } from "@/components/data-table"
import { DataTablePagination } from "@/components/data-table-pagination"
import { ErrorNotice } from "@/components/error-notice"
import { Badge } from "@/components/ui/badge"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type {
  SubscriptionListFilters,
  SubscriptionPage,
  SubscriptionRow,
} from "@/lib/types"

function statusVariant(status: string) {
  if (status === "Renewed") return "success"
  if (status === "Lapsed" || status === "Auto-Renew Failed") return "destructive"
  return "secondary"
}

const subscriptionColumns: DataTableColumn<SubscriptionRow>[] = [
  {
    id: "subscription_id",
    header: "Subscription",
    cell: (row) => <span className="font-mono text-xs">{row.SUBSCRIPTION_ID}</span>,
  },
  {
    id: "member",
    header: "Member",
    cell: (row) => (
      <div>
        <p className="font-medium">{row.MEMBER_NAME}</p>
        <p className="text-muted-foreground font-mono text-xs">{row.MEMBER_ID}</p>
      </div>
    ),
  },
  {
    id: "plan",
    header: "Plan",
    cell: (row) => (
      <div>
        <p className="font-mono text-xs">{row.PLAN_ID}</p>
        <p className="text-muted-foreground text-xs">{row.BILLING_CYCLE}</p>
      </div>
    ),
  },
  {
    id: "period",
    header: "Period",
    cell: (row) => (
      <span className="font-mono text-xs whitespace-nowrap">
        {row.START_DATE} → {row.END_DATE}
      </span>
    ),
  },
  {
    id: "status",
    header: "Status",
    cell: (row) => <Badge variant={statusVariant(row.STATUS)}>{row.STATUS}</Badge>,
  },
  {
    id: "renewal_channel",
    header: "Channel",
    cell: (row) => (
      <span className="text-muted-foreground text-xs whitespace-nowrap">
        {row.RENEWAL_CHANNEL}
      </span>
    ),
  },
]

function useSubscriptions(filters: SubscriptionListFilters) {
  return useQuery({
    queryKey: keys.subscriptionList(filters),
    queryFn: () => {
      const params = new URLSearchParams({
        page: String(filters.page),
        limit: String(filters.limit),
      })
      return fetchJson<SubscriptionPage>(`/api/subscriptions?${params.toString()}`)
    },
    placeholderData: keepPreviousData,
  })
}

export default function SubscriptionsPage() {
  const [page, setPage] = useState(1)
  const [limit, setLimit] = useState(15)
  const { data, isError, error, refetch } = useSubscriptions({ page, limit })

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
        columns={subscriptionColumns}
        data={data?.rows ?? []}
        rowKey={(row) => row.SUBSCRIPTION_ID}
        loading={!data}
        emptyState="No subscriptions found."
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
        <h1 className="text-2xl font-semibold tracking-tight">Subscriptions</h1>
        <p className="text-muted-foreground text-sm">
          Membership cycles across all branches, newest first.
        </p>
      </div>

      {content}
    </div>
  )
}
