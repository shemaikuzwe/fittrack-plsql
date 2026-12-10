"use client"

import { useState } from "react"
import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { BranchMomentumChart } from "@/components/charts/branch-momentum"
import { PlanVarianceChart } from "@/components/charts/plan-variance"
import { WorkoutMixChart } from "@/components/charts/workout-mix"
import { ErrorNotice } from "@/components/error-notice"
import { KpiCard } from "@/components/kpi-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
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
import { fetchJson } from "@/lib/api-client"
import { formatNumber } from "@/lib/format"
import { keys } from "@/lib/query-keys"
import {
  ANALYTICS_RANGES,
  type AnalyticsFilters,
  type AnalyticsPayload,
  type AnalyticsRange,
  type AttendanceOptions,
} from "@/lib/types"
import { cn } from "@/lib/utils"

const RANGE_LABELS: Record<AnalyticsRange, string> = {
  "3m": "Last 3 months",
  "6m": "Last 6 months",
  "12m": "Last 12 months",
}

function useAnalytics(filters: AnalyticsFilters) {
  return useQuery({
    queryKey: keys.analytics(filters),
    queryFn: () => {
      const params = new URLSearchParams({ range: filters.range })
      if (filters.branch) params.set("branch", filters.branch)
      return fetchJson<AnalyticsPayload>(`/api/analytics?${params.toString()}`)
    },
    placeholderData: keepPreviousData,
  })
}

function useBranchOptions() {
  return useQuery({
    queryKey: keys.attendanceOptions,
    queryFn: () => fetchJson<AttendanceOptions>("/api/attendance/options"),
  })
}

function delta(current: number, previous: number): number | undefined {
  if (previous === 0) return undefined
  return ((current - previous) / previous) * 100
}

export default function AnalyticsPage() {
  const [range, setRange] = useState<AnalyticsRange>("6m")
  const [branch, setBranch] = useState("")

  const { data, isError, error, refetch } = useAnalytics({ range, branch })
  const { data: options } = useBranchOptions()

  let content: React.ReactNode
  if (data) {
    content = <Analytics data={data} branch={branch} />
  } else if (isError) {
    content = <ErrorNotice message={error.message} onRetry={() => refetch()} />
  } else {
    content = <AnalyticsSkeleton />
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight">Analytics</h1>
          <p className="text-muted-foreground text-sm">
            Attendance, member, and payment trends anchored to the last complete month
            of records.
          </p>
        </div>

        <div className="flex flex-col gap-3 sm:flex-row">
          <Select
            value={range}
            onValueChange={(value) => setRange(value as AnalyticsRange)}
          >
            <SelectTrigger className="h-11 w-full sm:w-56" aria-label="Date range">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {ANALYTICS_RANGES.map((value) => (
                <SelectItem key={value} value={value}>
                  {RANGE_LABELS[value]}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>

          <Select
            value={branch || "all"}
            onValueChange={(value) => setBranch(value === "all" ? "" : value)}
          >
            <SelectTrigger
              className={cn("h-11 w-full sm:w-56", !branch && "text-muted-foreground")}
              aria-label="Branch"
            >
              <SelectValue placeholder="All branches" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="all">All branches</SelectItem>
              {(options?.branches ?? []).map((option) => (
                <SelectItem key={option.BRANCH_ID} value={option.BRANCH_ID}>
                  {option.CITY} ({option.BRANCH_ID})
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
      </div>

      {content}
    </div>
  )
}

function Analytics({ data, branch }: { data: AnalyticsPayload; branch: string }) {
  const { kpis, momentum, workouts, leaderboard, variance } = data
  const perMember = kpis.MEMBERS > 0 ? kpis.VISITS / kpis.MEMBERS : 0
  const prevPerMember =
    kpis.PREV_MEMBERS > 0 ? kpis.PREV_VISITS / kpis.PREV_MEMBERS : 0

  return (
    <div className="space-y-6">
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <KpiCard
          title="Total visits"
          value={formatNumber(kpis.VISITS)}
          description={`${kpis.RANGE_START} – ${kpis.RANGE_END}`}
          delta={delta(kpis.VISITS, kpis.PREV_VISITS)}
        />
        <KpiCard
          title="Active members"
          value={formatNumber(kpis.MEMBERS)}
          description="Distinct members who visited"
          delta={delta(kpis.MEMBERS, kpis.PREV_MEMBERS)}
        />
        <KpiCard
          title="Average visit"
          value={`${formatNumber(kpis.AVG_DURATION)} min`}
          description="Minutes per visit"
          delta={delta(kpis.AVG_DURATION, kpis.PREV_AVG_DURATION)}
        />
        <KpiCard
          title="Visits per member"
          value={perMember.toFixed(1)}
          description="Frequency within the window"
          delta={delta(perMember, prevPerMember)}
        />
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>Branch momentum</CardTitle>
            <CardDescription>
              {branch
                ? "Selected branch, latest complete month compared with the month before"
                : "Largest month-over-month changes across branches"}
            </CardDescription>
          </CardHeader>
          <CardContent className="h-80">
            <BranchMomentumChart data={momentum} />
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Workout mix</CardTitle>
            <CardDescription>Share of visits by workout type in the window</CardDescription>
          </CardHeader>
          <CardContent className="h-80">
            <WorkoutMixChart data={workouts} />
          </CardContent>
        </Card>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>Top members</CardTitle>
            <CardDescription>Top 10 by visits in the selected window</CardDescription>
          </CardHeader>
          <CardContent className="px-0">
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead className="w-12 pl-6">#</TableHead>
                  <TableHead>Member</TableHead>
                  <TableHead>Branch</TableHead>
                  <TableHead className="text-right">Visits</TableHead>
                  <TableHead className="pr-6 text-right">Minutes</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {leaderboard.length === 0 ? (
                  <TableRow>
                    <TableCell colSpan={5} className="text-muted-foreground py-8 text-center">
                      No visits match these filters.
                    </TableCell>
                  </TableRow>
                ) : (
                  leaderboard.map((row) => (
                    <TableRow key={row.MEMBER_ID}>
                      <TableCell className="text-muted-foreground pl-6 font-mono text-xs">
                        {row.VISIT_RANK}
                      </TableCell>
                      <TableCell>
                        <p className="font-medium">{row.FULL_NAME}</p>
                        <p className="text-muted-foreground font-mono text-xs">
                          {row.MEMBER_ID}
                        </p>
                      </TableCell>
                      <TableCell className="text-muted-foreground text-xs">
                        {row.CITY} ({row.BRANCH_ID})
                      </TableCell>
                      <TableCell className="text-right font-medium tabular-nums">
                        {formatNumber(row.VISITS)}
                      </TableCell>
                      <TableCell className="pr-6 text-right tabular-nums">
                        {formatNumber(row.MINUTES)}
                      </TableCell>
                    </TableRow>
                  ))
                )}
              </TableBody>
            </Table>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Payment vs plan average</CardTitle>
            <CardDescription>
              All-time subscriptions above or below their plan&apos;s average collected
              amount
            </CardDescription>
          </CardHeader>
          <CardContent className="h-80">
            <PlanVarianceChart data={variance} />
          </CardContent>
        </Card>
      </div>
    </div>
  )
}

function AnalyticsSkeleton() {
  return (
    <div className="space-y-6" aria-busy="true">
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {Array.from({ length: 4 }, (_, index) => (
          <Skeleton key={index} className="h-28 rounded-xl" />
        ))}
      </div>
      <div className="grid gap-4 lg:grid-cols-2">
        <Skeleton className="h-[23rem] rounded-xl" />
        <Skeleton className="h-[23rem] rounded-xl" />
      </div>
      <div className="grid gap-4 lg:grid-cols-2">
        <Skeleton className="h-[23rem] rounded-xl" />
        <Skeleton className="h-[23rem] rounded-xl" />
      </div>
    </div>
  )
}
