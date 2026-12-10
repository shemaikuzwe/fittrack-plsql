"use client"

import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  ReferenceLine,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts"
import { ChartEmpty } from "@/components/charts/chart-empty"
import { formatNumber } from "@/lib/format"
import type { BranchMomentum } from "@/lib/types"

type MomentumPoint = {
  branch: string
  month: string
  current: number
  prior: number
  change: number
}

export function BranchMomentumChart({ data }: { data: BranchMomentum[] }) {
  if (data.length === 0) return <ChartEmpty />

  const points: MomentumPoint[] = data.map((row) => ({
    branch: `${row.CITY} (${row.BRANCH_ID})`,
    month: row.MONTH_LABEL,
    current: row.VISITS,
    prior: row.PRIOR_VISITS,
    change: row.CHANGE_COUNT,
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
          dataKey="branch"
          tick={{ fontSize: 11 }}
          stroke="var(--muted-foreground)"
          width={126}
        />
        <ReferenceLine x={0} stroke="var(--muted-foreground)" />
        <Tooltip
          cursor={{ fill: "var(--muted)", opacity: 0.4 }}
          content={({ active, payload }) => {
            if (!active || !payload?.length) return null
            const point = payload[0].payload as MomentumPoint
            return (
              <div className="bg-popover rounded-md border px-3 py-2 text-xs shadow-sm">
                <p className="font-medium">{point.branch}</p>
                <p className="text-muted-foreground">
                  {point.month}: {formatNumber(point.current)} visits
                </p>
                <p className="text-muted-foreground">
                  Prior month: {formatNumber(point.prior)} visits
                </p>
                <p className={point.change >= 0 ? "text-emerald-600" : "text-destructive"}>
                  {point.change > 0 ? "+" : ""}
                  {formatNumber(point.change)} visits
                </p>
              </div>
            )
          }}
        />
        <Bar dataKey="change" maxBarSize={18}>
          {points.map((point) => (
            <Cell
              key={point.branch}
              fill={point.change >= 0 ? "var(--chart-2)" : "var(--chart-5)"}
            />
          ))}
        </Bar>
      </BarChart>
    </ResponsiveContainer>
  )
}
