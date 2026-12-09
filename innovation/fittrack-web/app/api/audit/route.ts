import { NextResponse } from "next/server"
import { getAuditRows } from "@/lib/queries"

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url)
  try {
    const rows = await getAuditRows(searchParams.get("result"), searchParams.get("user"))
    return NextResponse.json(rows)
  } catch (error) {
    console.error("audit query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
