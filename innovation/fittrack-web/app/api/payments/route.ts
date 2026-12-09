import { NextResponse } from "next/server"
import oracledb from "oracledb"
import { getConnection } from "@/lib/db"
import { getLockState, getSubscriptionOptions } from "@/lib/queries"
import type { PaymentFormPayload, PaymentInput } from "@/lib/types"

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

export async function POST(request: Request) {
  const body = (await request.json()) as PaymentInput

  let connection: oracledb.Connection | undefined
  try {
    connection = await getConnection()
    const result = await connection.execute(
      `BEGIN fittrack_api.prc_record_payment(
         p_subscription_id => :subscription,
         p_amount => :amount,
         p_method => :method,
         p_discount_pct => :discount,
         p_payment_id => :payment_id);
       END;`,
      {
        subscription: body.subscription,
        amount: body.amount,
        method: body.method,
        discount: body.discount,
        payment_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER },
      },
      { autoCommit: true },
    )
    const paymentId = (result.outBinds as { payment_id: number }).payment_id
    return NextResponse.json({ paymentId })
  } catch (error) {
    const err = error as { errorNum?: number; message: string }
    const denied = err.errorNum === 20010
    return NextResponse.json({ message: err.message }, { status: denied ? 409 : 500 })
  } finally {
    await connection?.close()
  }
}
