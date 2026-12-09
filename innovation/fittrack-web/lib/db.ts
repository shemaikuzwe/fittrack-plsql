import "server-only"
import oracledb from "oracledb"

const schema = process.env.ORACLE_SCHEMA ?? "ELIE_SHEMA"
if (!/^[A-Z0-9_]+$/.test(schema)) {
  throw new Error("ORACLE_SCHEMA must be a plain schema identifier")
}

export async function getConnection(): Promise<oracledb.Connection> {
  const connection = await oracledb.getConnection({
    user: process.env.ORACLE_USER,
    password: process.env.ORACLE_PASSWORD,
    connectString: process.env.ORACLE_CONNECT_STRING,
  })
  try {
    await connection.execute(`ALTER SESSION SET CURRENT_SCHEMA = ${schema}`)
  } catch (error) {
    await connection.close()
    throw error
  }
  return connection
}

export async function query<T>(sql: string, binds: oracledb.BindParameters = {}): Promise<T[]> {
  const connection = await getConnection()
  try {
    const result = await connection.execute(sql, binds, { outFormat: oracledb.OUT_FORMAT_OBJECT })
    return (result.rows ?? []) as T[]
  } finally {
    await connection.close()
  }
}
