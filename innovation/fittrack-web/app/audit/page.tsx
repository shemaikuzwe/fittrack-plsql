"use client"

import { useEffect, useState } from "react"
import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { DataTable, type DataTableColumn } from "@/components/data-table"
import { DataTablePagination } from "@/components/data-table-pagination"
import { ErrorNotice } from "@/components/error-notice"
import { Badge } from "@/components/ui/badge"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { AuditFilters, AuditPage, AuditRow } from "@/lib/types"

const auditColumns: DataTableColumn<AuditRow>[] = [
  {
    id: "changed_at",
    header: "Changed at",
    cell: (row) => <span className="font-mono text-xs whitespace-nowrap">{row.CHANGED_AT}</span>,
  },
  {
    id: "table_name",
    header: "Table",
    cell: (row) => <span className="font-mono text-xs">{row.TABLE_NAME}</span>,
  },
  {
    id: "action",
    header: "Action",
    cell: (row) => <span className="font-mono text-xs">{row.ACTION}</span>,
  },
  {
    id: "result",
    header: "Result",
    cell: (row) => (
      <Badge variant={row.RESULT === "DENIED" ? "destructive" : "success"}>{row.RESULT}</Badge>
    ),
  },
  {
    id: "changed_by",
    header: "Changed by",
    cell: (row) => <span className="font-mono text-xs">{row.CHANGED_BY}</span>,
  },
  {
    id: "message",
    header: "Message",
    className: "max-w-md",
    cell: (row) => <span className="text-muted-foreground text-xs">{row.MESSAGE ?? "—"}</span>,
  },
]

function useAudit(filters: AuditFilters) {
  return useQuery({
    queryKey: keys.auditList(filters),
    queryFn: () => {
      const params = new URLSearchParams({
        page: String(filters.page),
        limit: String(filters.limit),
      })
      if (filters.result) params.set("result", filters.result)
      if (filters.user) params.set("user", filters.user)
      return fetchJson<AuditPage>(`/api/audit?${params.toString()}`)
    },
    placeholderData: keepPreviousData,
  })
}

export default function AuditPage() {
  const [result, setResult] = useState("")
  const [userInput, setUserInput] = useState("")
  const [user, setUser] = useState("")
  const [page, setPage] = useState(1)
  const [limit, setLimit] = useState(15)

  useEffect(() => {
    const nextUser = userInput.trim()
    if (nextUser === user) return

    const timeout = setTimeout(() => {
      setUser(nextUser)
      setPage(1)
    }, 300)
    return () => clearTimeout(timeout)
  }, [userInput, user])

  const { data, isError, error, refetch } = useAudit({ result, user, page, limit })

  function handleResultChange(value: string) {
    setResult(value)
    setPage(1)
  }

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
        columns={auditColumns}
        data={data?.rows ?? []}
        rowKey={(row) => row.LOG_ID}
        search={{
          value: userInput,
          onChange: setUserInput,
          placeholder: "Search changed by",
        }}
        filters={[
          {
            id: "result",
            value: result,
            onChange: handleResultChange,
            placeholder: "Filter by result",
            allLabel: "All results",
            options: [
              { label: "Allowed", value: "ALLOWED" },
              { label: "Denied", value: "DENIED" },
            ],
          },
        ]}
        loading={!data}
        emptyState="No audit entries match these filters."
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
        <h1 className="text-2xl font-semibold tracking-tight">Audit log</h1>
        <p className="text-muted-foreground text-sm">
          Every allowed and denied write the guard triggers saw.
        </p>
      </div>

      {content}
    </div>
  )
}
