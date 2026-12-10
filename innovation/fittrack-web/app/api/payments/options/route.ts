import { NextResponse } from "next/server"
import { getLockState, getSubscriptionOptions } from "@/lib/queries"
import type { PaymentFormPayload } from "@/lib/types"

export async function GET() {
  try {
    const [lockRows, subscriptions] = await Promise.all([getLockState(), getSubscriptionOptions()])
    const payload: PaymentFormPayload = { lock: lockRows[0], subscriptions }
    return NextResponse.json(payload)
  } catch (error) {
    console.error("payment form query failed", error)
    return NextResponse.json({ message: "Database unavailable" }, { status: 503 })
  }
}
