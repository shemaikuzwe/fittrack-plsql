import { NextResponse } from "next/server"
import { getAuditPage } from "@/lib/queries"

const RESULTS = new Set(["ALLOWED", "DENIED"])

function positiveInt(value: string | null, fallback: number) {
  const parsed = Number.parseInt(value ?? "", 10)
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback
}

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url)
  const resultParam = searchParams.get("result")
  const result = resultParam && RESULTS.has(resultParam) ? resultParam : null
  const changedBy = searchParams.get("user")?.trim() || null
  const page = positiveInt(searchParams.get("page"), 1)
  const limit = Math.min(positiveInt(searchParams.get("limit"), 15), 100)

  try {
    const { rows, total } = await getAuditPage({ result, changedBy, page, limit })
    return NextResponse.json({ rows, total, page, limit })
  } catch (error) {
    console.error("audit query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
