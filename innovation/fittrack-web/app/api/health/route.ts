import { getConnectionInfo } from "@/lib/queries"

export async function GET() {
  try {
    const [info] = await getConnectionInfo()
    return Response.json({
      ok: true,
      pdb: info.PDB,
      loginUser: info.LOGIN_USER,
      database: info.DB_NAME,
    })
  } catch (error) {
    return Response.json({ ok: false, error: (error as Error).message }, { status: 503 })
  }
}
