"use client"

import { useState } from "react"
import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input, Select } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Skeleton } from "@/components/ui/skeleton"
import { ErrorNotice } from "@/components/error-notice"
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { AuditFilters, AuditRow } from "@/lib/types"

function useAudit(filters: AuditFilters) {
  return useQuery({
    queryKey: keys.auditList(filters),
    queryFn: () => {
      const params = new URLSearchParams()
      if (filters.result) params.set("result", filters.result)
      if (filters.user) params.set("user", filters.user)
      const query = params.toString()
      return fetchJson<AuditRow[]>(`/api/audit${query ? `?${query}` : ""}`)
    },
    placeholderData: keepPreviousData,
  })
}

export default function AuditPage() {
  const [filters, setFilters] = useState<AuditFilters>({ result: "", user: "" })
  const { data, isError, isFetching, error, refetch } = useAudit(filters)

  function applyFilters(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    setFilters({
      result: String(form.get("result") ?? ""),
      user: String(form.get("user") ?? ""),
    })
  }

  let content: React.ReactNode
  if (!data && isError) {
    content = <ErrorNotice message={error.message} onRetry={() => refetch()} />
  } else if (!data) {
    content = <AuditSkeleton />
  } else {
    content = (
      <>
        <p className="text-muted-foreground text-xs">
          {data.length} row{data.length === 1 ? "" : "s"}
          {filters.user ? ` matching the literal text “${filters.user}”` : ""}
          {isFetching ? " · refreshing…" : ""}
        </p>

        <div className="rounded-lg border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Changed at</TableHead>
                <TableHead>Table</TableHead>
                <TableHead>Action</TableHead>
                <TableHead>Result</TableHead>
                <TableHead>Changed by</TableHead>
                <TableHead>Message</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.map((row) => (
                <TableRow key={row.LOG_ID}>
                  <TableCell className="font-mono text-xs whitespace-nowrap">
                    {row.CHANGED_AT}
                  </TableCell>
                  <TableCell className="font-mono text-xs">{row.TABLE_NAME}</TableCell>
                  <TableCell className="font-mono text-xs">{row.ACTION}</TableCell>
                  <TableCell>
                    <Badge variant={row.RESULT === "DENIED" ? "destructive" : "success"}>
                      {row.RESULT}
                    </Badge>
                  </TableCell>
                  <TableCell className="font-mono text-xs">{row.CHANGED_BY}</TableCell>
                  <TableCell className="text-muted-foreground max-w-md text-xs">
                    {row.MESSAGE ?? "—"}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      </>
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Audit log</h1>
        <p className="text-muted-foreground text-sm">
          Every allowed and denied write the guard triggers saw, read live from AUDIT_LOG.
        </p>
      </div>

      <form onSubmit={applyFilters} className="flex flex-wrap items-end gap-3">
        <div className="grid gap-2">
          <Label htmlFor="result">Result</Label>
          <Select id="result" name="result" defaultValue={filters.result} className="w-40">
            <option value="">All</option>
            <option value="ALLOWED">Allowed</option>
            <option value="DENIED">Denied</option>
          </Select>
        </div>
        <div className="grid gap-2">
          <Label htmlFor="user">Changed by</Label>
          <Input
            id="user"
            name="user"
            defaultValue={filters.user}
            placeholder="e.g. ELIE_SHEMA"
            className="w-64"
          />
        </div>
        <Button type="submit" variant="outline">
          Filter
        </Button>
      </form>

      {content}
    </div>
  )
}

function AuditSkeleton() {
  return (
    <div className="space-y-3" aria-busy="true">
      <Skeleton className="h-3 w-24" />
      <div className="space-y-px rounded-lg border p-3">
        {Array.from({ length: 8 }, (_, index) => (
          <Skeleton key={index} className="h-9 rounded-none" />
        ))}
      </div>
    </div>
  )
}
