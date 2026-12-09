import { NextResponse } from "next/server"
import {
  getBranchVisits,
  getDailyVisits,
  getDeniedAttempts,
  getKpis,
  getPaymentMethods,
} from "@/lib/queries"
import type { DashboardPayload } from "@/lib/types"

export async function GET() {
  try {
    const [kpiRows, branches, daily, methods, denied] = await Promise.all([
      getKpis(),
      getBranchVisits(),
      getDailyVisits(),
      getPaymentMethods(),
      getDeniedAttempts(),
    ])
    const payload: DashboardPayload = { kpis: kpiRows[0], branches, daily, methods, denied }
    return NextResponse.json(payload)
  } catch (error) {
    console.error("dashboard query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
