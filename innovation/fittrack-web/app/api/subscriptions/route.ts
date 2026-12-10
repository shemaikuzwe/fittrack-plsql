import { NextResponse } from "next/server"
import { getSubscriptionPage } from "@/lib/queries"

function positiveInt(value: string | null, fallback: number) {
  const parsed = Number.parseInt(value ?? "", 10)
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback
}

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url)
  const page = positiveInt(searchParams.get("page"), 1)
  const limit = Math.min(positiveInt(searchParams.get("limit"), 15), 100)

  try {
    const { rows, total } = await getSubscriptionPage({ page, limit })
    return NextResponse.json({ rows, total, page, limit })
  } catch (error) {
    console.error("subscription list query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
