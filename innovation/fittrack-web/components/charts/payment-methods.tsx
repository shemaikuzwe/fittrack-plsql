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
import { formatMoney } from "@/lib/format"

const methodColors: Record<string, string> = {
  UPI: "var(--chart-1)",
  "Debit Card": "var(--chart-2)",
  "Credit Card": "var(--chart-3)",
  "Net Banking": "var(--chart-4)",
  Cash: "var(--chart-5)",
}

export function PaymentMethodsChart({
  data,
}: {
  data: { method: string; total: number; payments: number }[]
}) {
  return (
    <ResponsiveContainer width="100%" height="100%">
      <BarChart
        data={data}
        layout="vertical"
        margin={{ top: 8, right: 16, left: 8, bottom: 0 }}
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
          tickFormatter={(value: number) => formatMoney(value)}
        />
        <YAxis
          type="category"
          dataKey="method"
          tick={{ fontSize: 12 }}
          stroke="var(--muted-foreground)"
          width={92}
        />
        <Tooltip
          formatter={(value) => formatMoney(Number(value))}
          contentStyle={{
            background: "var(--popover)",
            border: "1px solid var(--border)",
            borderRadius: 8,
            fontSize: 12,
          }}
        />
        <Bar dataKey="total" name="Collected" radius={[0, 4, 4, 0]}>
          {data.map((entry) => (
            <Cell
              key={entry.method}
              fill={methodColors[entry.method] ?? "var(--chart-1)"}
            />
          ))}
        </Bar>
      </BarChart>
    </ResponsiveContainer>
  )
}
