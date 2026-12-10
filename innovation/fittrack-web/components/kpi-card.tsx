import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { MinusIcon, TrendingDownIcon, TrendingUpIcon } from "lucide-react"
import { cn } from "@/lib/utils"

export function KpiCard({
  title,
  value,
  description,
  delta,
}: {
  title: string
  value: string
  description: string
  delta?: number
}) {
  return (
    <Card className="py-4">
      <CardHeader>
        <CardDescription>{title}</CardDescription>
        <CardTitle className="text-2xl tabular-nums">{value}</CardTitle>
      </CardHeader>
      <CardContent className="text-muted-foreground flex items-center justify-between gap-2 text-xs">
        <span>{description}</span>
        {delta === undefined ? null : (
          <span
            title="Compared with the prior period of equal length"
            className={cn(
              "inline-flex shrink-0 items-center gap-1 font-medium tabular-nums",
              delta > 0 && "text-emerald-600 dark:text-emerald-400",
              delta < 0 && "text-destructive",
            )}
          >
            {delta > 0 ? (
              <TrendingUpIcon className="size-3.5" />
            ) : delta < 0 ? (
              <TrendingDownIcon className="size-3.5" />
            ) : (
              <MinusIcon className="size-3.5" />
            )}
            {Math.abs(delta).toFixed(1)}%
          </span>
        )}
      </CardContent>
    </Card>
  )
}
