"use client"

import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts"
import { ChartEmpty } from "@/components/charts/chart-empty"
import { formatNumber } from "@/lib/format"
import type { WorkoutMix } from "@/lib/types"

const colors = [
  "var(--chart-1)",
  "var(--chart-2)",
  "var(--chart-3)",
  "var(--chart-4)",
  "var(--chart-5)",
]

type MixPoint = {
  workout: string
  visits: number
  share: number
}

export function WorkoutMixChart({ data }: { data: WorkoutMix[] }) {
  if (data.length === 0) return <ChartEmpty />

  const points: MixPoint[] = data.map((row) => ({
    workout: row.WORKOUT_TYPE,
    visits: row.VISITS,
    share: row.SHARE_PCT,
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
          dataKey="workout"
          tick={{ fontSize: 11 }}
          stroke="var(--muted-foreground)"
          width={150}
        />
        <Tooltip
          cursor={{ fill: "var(--muted)", opacity: 0.4 }}
          content={({ active, payload }) => {
            if (!active || !payload?.length) return null
            const point = payload[0].payload as MixPoint
            return (
              <div className="bg-popover rounded-md border px-3 py-2 text-xs shadow-sm">
                <p className="font-medium">{point.workout}</p>
                <p className="text-muted-foreground">
                  {formatNumber(point.visits)} visits
                </p>
                <p className="text-muted-foreground">{point.share}% of all visits</p>
              </div>
            )
          }}
        />
        <Bar dataKey="visits" maxBarSize={24} radius={[0, 4, 4, 0]}>
          {points.map((point, index) => (
            <Cell key={point.workout} fill={colors[index % colors.length]} />
          ))}
        </Bar>
      </BarChart>
    </ResponsiveContainer>
  )
}
