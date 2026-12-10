"use client"

import type { Key, ReactNode } from "react"
import { SearchIcon } from "lucide-react"
import { Input } from "@/components/ui/input"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { Skeleton } from "@/components/ui/skeleton"
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table"
import { cn } from "@/lib/utils"

export type DataTableColumn<TData> = {
  id: string
  header: ReactNode
  cell: (row: TData) => ReactNode
  className?: string
}

export type DataTableFilter = {
  id: string
  value: string
  onChange: (value: string) => void
  options: { label: string; value: string }[]
  placeholder?: string
  allLabel?: string
}

export type DataTableSearch = {
  value: string
  onChange: (value: string) => void
  placeholder?: string
}

type DataTableProps<TData> = {
  columns: DataTableColumn<TData>[]
  data: TData[]
  rowKey: (row: TData) => Key
  search?: DataTableSearch
  filters?: DataTableFilter[]
  controls?: ReactNode
  actions?: ReactNode
  loading?: boolean
  loadingRows?: number
  emptyState?: ReactNode
  footer?: ReactNode
}

export function DataTable<TData>({
  columns,
  data,
  rowKey,
  search,
  filters = [],
  controls,
  actions,
  loading = false,
  loadingRows = 8,
  emptyState = "No results found",
  footer,
}: DataTableProps<TData>) {
  const hasToolbar = Boolean(search) || filters.length > 0 || Boolean(controls) || Boolean(actions)

  return (
    <div className="overflow-hidden rounded-lg border">
      {hasToolbar && (
        <div className="flex flex-col gap-3 border-b p-4 sm:flex-row sm:flex-wrap sm:items-center sm:justify-between">
          {search ? (
            <div className="relative w-full sm:max-w-xs">
              <SearchIcon className="text-muted-foreground pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2" />
              <Input
                value={search.value}
                onChange={(event) => search.onChange(event.target.value)}
                placeholder={search.placeholder ?? "Search"}
                aria-label={search.placeholder ?? "Search"}
                className="h-11 pl-9"
              />
            </div>
          ) : null}

          {filters.length > 0 || controls || actions ? (
            <div className="flex flex-col gap-3 sm:ml-auto sm:flex-row sm:flex-wrap sm:items-center">
              {filters.map((filter) => (
                <Select
                  key={filter.id}
                  value={filter.value || "all"}
                  onValueChange={(value) => filter.onChange(value === "all" ? "" : value)}
                >
                  <SelectTrigger
                    id={filter.id}
                    className={cn(
                      "h-11 w-full sm:w-56",
                      !filter.value && "text-muted-foreground",
                    )}
                  >
                    <SelectValue placeholder={filter.placeholder ?? "Filter"} />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="all">
                      {filter.allLabel ?? filter.placeholder ?? "All"}
                    </SelectItem>
                    {filter.options.map((option) => (
                      <SelectItem key={option.value} value={option.value}>
                        {option.label}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              ))}
              {controls}
              {actions}
            </div>
          ) : null}
        </div>
      )}

      <Table>
        <TableHeader>
          <TableRow>
            {columns.map((column) => (
              <TableHead key={column.id}>{column.header}</TableHead>
            ))}
          </TableRow>
        </TableHeader>
        <TableBody>
          {loading ? (
            Array.from({ length: loadingRows }, (_, rowIndex) => (
              <TableRow key={rowIndex}>
                {columns.map((column) => (
                  <TableCell key={column.id} className={column.className}>
                    <Skeleton className="h-4 w-24" />
                  </TableCell>
                ))}
              </TableRow>
            ))
          ) : data.length > 0 ? (
            data.map((row) => (
              <TableRow key={rowKey(row)}>
                {columns.map((column) => (
                  <TableCell key={column.id} className={column.className}>
                    {column.cell(row)}
                  </TableCell>
                ))}
              </TableRow>
            ))
          ) : (
            <TableRow>
              <TableCell
                colSpan={columns.length}
                className="text-muted-foreground h-32 text-center text-sm"
              >
                {emptyState}
              </TableCell>
            </TableRow>
          )}
        </TableBody>
      </Table>
      {footer}
    </div>
  )
}
