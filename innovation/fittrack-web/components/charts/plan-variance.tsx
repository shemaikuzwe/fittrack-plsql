"use client"

import {
  Bar,
  BarChart,
  CartesianGrid,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts"
import { ChartEmpty } from "@/components/charts/chart-empty"
import { formatCurrency, formatNumber } from "@/lib/format"
import type { PlanVariance } from "@/lib/types"

type VariancePoint = {
  plan: string
  cycle: string
  above: number
  below: number
  subscriptions: number
  avgPaid: number
}

export function PlanVarianceChart({ data }: { data: PlanVariance[] }) {
  if (data.length === 0) return <ChartEmpty />

  const points: VariancePoint[] = data.map((row) => ({
    plan: `${row.BILLING_CYCLE} (${row.PLAN_ID})`,
    cycle: row.BILLING_CYCLE,
    above: row.ABOVE_COUNT,
    below: row.BELOW_COUNT,
    subscriptions: row.SUBSCRIPTIONS,
    avgPaid: row.AVG_PAID,
  }))

  return (
    <ResponsiveContainer width="100%" height="100%">
      <BarChart
        data={points}
        layout="vertical"
        margin={{ top: 8, right: 20, left: 8, bottom: 0 }}
      >
        <CartesianGrid
          strokeDasharray="3 3"
          stroke="var(--border)"
          horizontal={false}
        />
        <XAxis
          type="number"
          tick={{ fontSize: 11 }}
          stroke="var(--muted-foreground)"
          tickFormatter={(value: number) => formatNumber(value)}
        />
        <YAxis
          type="category"
          dataKey="plan"
          tick={{ fontSize: 11 }}
          stroke="var(--muted-foreground)"
          width={146}
        />
        <Tooltip
          cursor={{ fill: "var(--muted)", opacity: 0.4 }}
          content={({ active, payload }) => {
            if (!active || !payload?.length) return null
            const point = payload[0].payload as VariancePoint
            return (
              <div className="bg-popover rounded-md border px-3 py-2 text-xs shadow-sm">
                <p className="font-medium">{point.plan}</p>
                <p className="text-muted-foreground">
                  Average collected: {formatCurrency(point.avgPaid)}
                </p>
                <p className="text-muted-foreground">
                  {formatNumber(point.above)} above / {formatNumber(point.below)} below
                  average
                </p>
                <p className="text-muted-foreground">
                  {formatNumber(point.subscriptions)} subscriptions with payments
                </p>
              </div>
            )
          }}
        />
        <Legend wrapperStyle={{ fontSize: 12 }} />
        <Bar
          dataKey="above"
          stackId="plan"
          name="Above plan average"
          fill="var(--chart-2)"
          maxBarSize={24}
        />
        <Bar
          dataKey="below"
          stackId="plan"
          name="Below plan average"
          fill="var(--chart-5)"
          maxBarSize={24}
        />
      </BarChart>
    </ResponsiveContainer>
  )
}
