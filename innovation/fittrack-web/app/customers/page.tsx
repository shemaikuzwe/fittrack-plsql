"use client"

import { useState } from "react"
import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { DataTable, type DataTableColumn } from "@/components/data-table"
import { DataTablePagination } from "@/components/data-table-pagination"
import { ErrorNotice } from "@/components/error-notice"
import { Badge } from "@/components/ui/badge"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { CustomerListFilters, CustomerPage, CustomerRow } from "@/lib/types"

const customerColumns: DataTableColumn<CustomerRow>[] = [
  {
    id: "member",
    header: "Customer",
    cell: (row) => (
      <div>
        <p className="font-medium">{row.FULL_NAME}</p>
        <p className="text-muted-foreground font-mono text-xs">{row.MEMBER_ID}</p>
      </div>
    ),
  },
  {
    id: "branch",
    header: "Home branch",
    cell: (row) => (
      <div>
        <p>{row.CITY}</p>
        <p className="text-muted-foreground font-mono text-xs">{row.BRANCH_ID}</p>
      </div>
    ),
  },
  {
    id: "tier",
    header: "Tier",
    cell: (row) => <Badge variant="secondary">{row.MEMBERSHIP_TIER}</Badge>,
  },
  {
    id: "goal",
    header: "Goal",
    cell: (row) => <span className="text-muted-foreground text-xs">{row.PRIMARY_GOAL}</span>,
  },
  {
    id: "join_date",
    header: "Joined",
    cell: (row) => (
      <span className="font-mono text-xs whitespace-nowrap">{row.JOIN_DATE}</span>
    ),
  },
]

function useCustomers(filters: CustomerListFilters) {
  return useQuery({
    queryKey: keys.customerList(filters),
    queryFn: () => {
      const params = new URLSearchParams({
        page: String(filters.page),
        limit: String(filters.limit),
      })
      return fetchJson<CustomerPage>(`/api/customers?${params.toString()}`)
    },
    placeholderData: keepPreviousData,
  })
}

export default function CustomersPage() {
  const [page, setPage] = useState(1)
  const [limit, setLimit] = useState(15)
  const { data, isError, error, refetch } = useCustomers({ page, limit })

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
        columns={customerColumns}
        data={data?.rows ?? []}
        rowKey={(row) => row.MEMBER_ID}
        loading={!data}
        emptyState="No customers found."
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
        <h1 className="text-2xl font-semibold tracking-tight">Customers</h1>
        <p className="text-muted-foreground text-sm">
          Gym members across all branches, most recent sign-ups first.
        </p>
      </div>

      {content}
    </div>
  )
}
