import { NextResponse } from "next/server"
import oracledb from "oracledb"
import { getConnection } from "@/lib/db"
import { getPaymentPage } from "@/lib/queries"
import type { PaymentInput } from "@/lib/types"

function positiveInt(value: string | null, fallback: number) {
  const parsed = Number.parseInt(value ?? "", 10)
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback
}

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url)
  const page = positiveInt(searchParams.get("page"), 1)
  const limit = Math.min(positiveInt(searchParams.get("limit"), 15), 100)

  try {
    const { rows, total } = await getPaymentPage({ page, limit })
    return NextResponse.json({ rows, total, page, limit })
  } catch (error) {
    console.error("payment list query failed", error)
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
