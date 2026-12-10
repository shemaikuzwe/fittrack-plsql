import { NextResponse } from "next/server"
import {
  getAnalyticsKpis,
  getBranchMomentum,
  getPlanVariance,
  getTopMembers,
  getWorkoutMix,
} from "@/lib/queries"
import {
  ANALYTICS_RANGES,
  type AnalyticsPayload,
  type AnalyticsRange,
} from "@/lib/types"

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url)
  const rangeParam = searchParams.get("range") ?? ""
  const range: AnalyticsRange = (ANALYTICS_RANGES as readonly string[]).includes(rangeParam)
    ? (rangeParam as AnalyticsRange)
    : "6m"
  const months = Number.parseInt(range, 10)

  const branchParam = searchParams.get("branch")?.trim() ?? ""
  const branch = /^[A-Za-z0-9-]{1,12}$/.test(branchParam) ? branchParam : null

  try {
    const [kpis, momentum, workouts, leaderboard, variance] = await Promise.all([
      getAnalyticsKpis({ months, branch }),
      getBranchMomentum({ branch }),
      getWorkoutMix({ months, branch }),
      getTopMembers({ months, branch }),
      getPlanVariance({ branch }),
    ])

    const payload: AnalyticsPayload = {
      kpis: kpis[0],
      momentum,
      workouts,
      leaderboard,
      variance,
    }
    return NextResponse.json(payload)
  } catch (error) {
    console.error("analytics query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
