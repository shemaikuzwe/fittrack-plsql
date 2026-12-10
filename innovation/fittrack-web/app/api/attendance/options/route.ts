import { NextResponse } from "next/server"
import { getBranchOptions } from "@/lib/queries"
import type { AttendanceOptions } from "@/lib/types"

export async function GET() {
  try {
    const branches = await getBranchOptions()
    const payload: AttendanceOptions = { branches }
    return NextResponse.json(payload)
  } catch (error) {
    console.error("attendance options query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
