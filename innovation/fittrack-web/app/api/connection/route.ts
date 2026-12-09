import { NextResponse } from "next/server"
import { getConnectionInfo } from "@/lib/queries"

export async function GET() {
  try {
    const [info] = await getConnectionInfo()
    return NextResponse.json(info)
  } catch {
    return NextResponse.json({ message: "Database unreachable" }, { status: 503 })
  }
}
