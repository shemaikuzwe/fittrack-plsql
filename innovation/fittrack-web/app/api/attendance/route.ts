import { NextResponse } from "next/server"
import { getAttendancePage } from "@/lib/queries"
import { WORKOUT_TYPES } from "@/lib/types"

function positiveInt(value: string | null, fallback: number) {
  const parsed = Number.parseInt(value ?? "", 10)
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback
}

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url)
  const page = positiveInt(searchParams.get("page"), 1)
  const limit = Math.min(positiveInt(searchParams.get("limit"), 15), 100)

  const workoutParam = searchParams.get("workout") ?? ""
  const workout = (WORKOUT_TYPES as readonly string[]).includes(workoutParam)
    ? workoutParam
    : null
  const statusParam = searchParams.get("status") ?? ""
  const status = statusParam === "in" || statusParam === "out" ? statusParam : null
  const branch = searchParams.get("branch")?.trim() || null
  const dateParam = searchParams.get("date") ?? ""
  const date = /^\d{4}-\d{2}-\d{2}$/.test(dateParam) ? dateParam : null
  const member = searchParams.get("member")?.trim() || null

  try {
    const { rows, total } = await getAttendancePage({
      workout,
      branch,
      status,
      date,
      member,
      page,
      limit,
    })
    return NextResponse.json({ rows, total, page, limit })
  } catch (error) {
    console.error("attendance list query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
