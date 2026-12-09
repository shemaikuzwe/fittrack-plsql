"use client"

import { useQuery } from "@tanstack/react-query"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Skeleton } from "@/components/ui/skeleton"
import { ErrorNotice } from "@/components/error-notice"
import { KpiCard } from "@/components/kpi-card"
import { MonthlyVisitsChart } from "@/components/charts/monthly-visits"
import { DailyVisitsChart } from "@/components/charts/daily-visits"
import { PaymentMethodsChart } from "@/components/charts/payment-methods"
import { DeniedAttemptsChart } from "@/components/charts/denied-attempts"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { DashboardPayload } from "@/lib/types"
import {
  formatMoney,
  formatNumber,
  toDailyVisits,
  toDeniedAttempts,
  toMonthlyVisits,
} from "@/lib/format"

function useDashboard() {
  return useQuery({
    queryKey: keys.dashboard,
    queryFn: () => fetchJson<DashboardPayload>("/api/dashboard"),
  })
}

export default function DashboardPage() {
  const { data, isError, error, refetch } = useDashboard()

  let content: React.ReactNode
  if (data) {
    content = <Dashboard data={data} />
  } else if (isError) {
    content = <ErrorNotice message={error.message} onRetry={() => refetch()} />
  } else {
    content = <DashboardSkeleton />
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">FitTrack operations</h1>
        <p className="text-muted-foreground text-sm">
          Read live from the project PDB through PL/SQL views and analytic SQL.
        </p>
      </div>
      {content}
    </div>
  )
}

function Dashboard({ data }: { data: DashboardPayload }) {
  const { kpis, branches, daily, methods, denied } = data
  const monthly = toMonthlyVisits(branches)

  return (
    <div className="space-y-6">
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <KpiCard
          title="Members"
          value={formatNumber(kpis.MEMBERS)}
          description="Total member records"
        />
        <KpiCard
          title="Expiring in 7 days"
          value={formatNumber(kpis.EXPIRING_7D)}
          description="Subscriptions ending this week"
        />
        <KpiCard
          title="Visits, 30 days"
          value={formatNumber(kpis.VISITS_30D)}
          description={`Attendance window ending ${kpis.DATA_AS_OF}`}
        />
        <KpiCard
          title="Collected, 30 days"
          value={formatMoney(kpis.COLLECTED_30D)}
          description="Payments in the last month of records"
        />
      </div>

      <div className="grid gap-4 lg:grid-cols-3">
        <Card className="lg:col-span-2">
          <CardHeader>
            <CardTitle>Monthly visits, top 5 branches</CardTitle>
            <CardDescription>Last 12 months of attendance records</CardDescription>
          </CardHeader>
          <CardContent className="h-72">
            <MonthlyVisitsChart data={monthly.data} series={monthly.series} />
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Payments by method</CardTitle>
            <CardDescription>Collected value, last 12 months</CardDescription>
          </CardHeader>
          <CardContent className="h-72">
            <PaymentMethodsChart
              data={methods.map((row) => ({
                method: row.METHOD,
                total: row.TOTAL,
                payments: row.PAYMENTS,
              }))}
            />
          </CardContent>
        </Card>

        <Card className="lg:col-span-2">
          <CardHeader>
            <CardTitle>Daily attendance</CardTitle>
            <CardDescription>Visits per day in the last two complete months</CardDescription>
          </CardHeader>
          <CardContent className="h-72">
            <DailyVisitsChart data={toDailyVisits(daily)} />
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Denied writes</CardTitle>
            <CardDescription>Attempts blocked by the guard triggers</CardDescription>
          </CardHeader>
          <CardContent className="h-72">
            <DeniedAttemptsChart {...toDeniedAttempts(denied)} />
          </CardContent>
        </Card>
      </div>
    </div>
  )
}

function DashboardSkeleton() {
  return (
    <div className="space-y-6" aria-busy="true">
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {Array.from({ length: 4 }, (_, index) => (
          <Skeleton key={index} className="h-28 rounded-xl" />
        ))}
      </div>
      <div className="grid gap-4 lg:grid-cols-3">
        <Skeleton className="h-[23rem] rounded-xl lg:col-span-2" />
        <Skeleton className="h-[23rem] rounded-xl" />
        <Skeleton className="h-[23rem] rounded-xl lg:col-span-2" />
        <Skeleton className="h-[23rem] rounded-xl" />
      </div>
    </div>
  )
}
