"use client"

import { useEffect, useState } from "react"
import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { DataTable, type DataTableColumn } from "@/components/data-table"
import { DataTablePagination } from "@/components/data-table-pagination"
import { ErrorNotice } from "@/components/error-notice"
import { Badge } from "@/components/ui/badge"
import { DatePicker } from "@/components/ui/date-picker"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import {
  WORKOUT_TYPES,
  type AttendanceFilters,
  type AttendanceOptions,
  type AttendancePage,
  type AttendanceRow,
} from "@/lib/types"

const attendanceColumns: DataTableColumn<AttendanceRow>[] = [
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
    id: "branch",
    header: "Branch",
    cell: (row) => (
      <div>
        <p>{row.CITY}</p>
        <p className="text-muted-foreground font-mono text-xs">{row.BRANCH_ID}</p>
      </div>
    ),
  },
  {
    id: "workout",
    header: "Workout",
    cell: (row) => <Badge variant="secondary">{row.WORKOUT_TYPE}</Badge>,
  },
  {
    id: "trainer",
    header: "Trainer",
    cell: (row) => (
      <span className="text-muted-foreground text-xs">{row.TRAINER_NAME ?? "—"}</span>
    ),
  },
  {
    id: "date",
    header: "Date",
    cell: (row) => (
      <span className="font-mono text-xs whitespace-nowrap">{row.VISIT_DATE}</span>
    ),
  },
  {
    id: "duration",
    header: "Duration",
    cell: (row) => (
      <span className="text-muted-foreground text-xs whitespace-nowrap">
        {row.DURATION_MINUTES} min
      </span>
    ),
  },
  {
    id: "status",
    header: "Status",
    cell: (row) => (
      <Badge variant={row.STATUS === "In gym" ? "outline" : "secondary"}>{row.STATUS}</Badge>
    ),
  },
]

function useAttendance(filters: AttendanceFilters) {
  return useQuery({
    queryKey: keys.attendanceList(filters),
    queryFn: () => {
      const params = new URLSearchParams({
        page: String(filters.page),
        limit: String(filters.limit),
      })
      if (filters.workout) params.set("workout", filters.workout)
      if (filters.branch) params.set("branch", filters.branch)
      if (filters.status) params.set("status", filters.status)
      if (filters.date) params.set("date", filters.date)
      if (filters.member) params.set("member", filters.member)
      return fetchJson<AttendancePage>(`/api/attendance?${params.toString()}`)
    },
    placeholderData: keepPreviousData,
  })
}

function useAttendanceOptions() {
  return useQuery({
    queryKey: keys.attendanceOptions,
    queryFn: () => fetchJson<AttendanceOptions>("/api/attendance/options"),
  })
}

function toDateParam(date: Date) {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, "0")
  const day = String(date.getDate()).padStart(2, "0")
  return `${year}-${month}-${day}`
}

export default function AttendancePage() {
  const [workout, setWorkout] = useState("")
  const [branch, setBranch] = useState("")
  const [status, setStatus] = useState("")
  const [date, setDate] = useState<Date | undefined>()
  const [memberInput, setMemberInput] = useState("")
  const [member, setMember] = useState("")
  const [page, setPage] = useState(1)
  const [limit, setLimit] = useState(15)

  useEffect(() => {
    const nextMember = memberInput.trim()
    if (nextMember === member) return

    const timeout = setTimeout(() => {
      setMember(nextMember)
      setPage(1)
    }, 300)
    return () => clearTimeout(timeout)
  }, [memberInput, member])

  const { data, isError, error, refetch } = useAttendance({
    workout,
    branch,
    status,
    date: date ? toDateParam(date) : "",
    member,
    page,
    limit,
  })
  const { data: options } = useAttendanceOptions()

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
        columns={attendanceColumns}
        data={data?.rows ?? []}
        rowKey={(row) => row.CHECKIN_ID}
        search={{
          value: memberInput,
          onChange: setMemberInput,
          placeholder: "Search member",
        }}
        controls={
          <DatePicker
            value={date}
            onChange={(next) => {
              setDate(next)
              setPage(1)
            }}
            placeholder="Filter by date"
          />
        }
        filters={[
          {
            id: "workout",
            value: workout,
            onChange: (value) => {
              setWorkout(value)
              setPage(1)
            },
            placeholder: "Filter by workout",
            allLabel: "All workouts",
            options: WORKOUT_TYPES.map((type) => ({ label: type, value: type })),
          },
          {
            id: "branch",
            value: branch,
            onChange: (value) => {
              setBranch(value)
              setPage(1)
            },
            placeholder: "Filter by branch",
            allLabel: "All branches",
            options: (options?.branches ?? []).map((option) => ({
              label: `${option.CITY} (${option.BRANCH_ID})`,
              value: option.BRANCH_ID,
            })),
          },
          {
            id: "status",
            value: status,
            onChange: (value) => {
              setStatus(value)
              setPage(1)
            },
            placeholder: "Filter by status",
            allLabel: "All statuses",
            options: [
              { label: "In gym", value: "in" },
              { label: "Completed", value: "out" },
            ],
          },
        ]}
        loading={!data}
        emptyState="No visits match these filters."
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
        <h1 className="text-2xl font-semibold tracking-tight">Attendance</h1>
        <p className="text-muted-foreground text-sm">
          Every gym visit across all branches, newest first.
        </p>
      </div>

      {content}
    </div>
  )
}
