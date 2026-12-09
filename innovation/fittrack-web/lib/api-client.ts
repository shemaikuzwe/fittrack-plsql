export class ApiError extends Error {
  readonly status: number

  constructor(message: string, status: number) {
    super(message)
    this.name = "ApiError"
    this.status = status
  }
}

type JsonRequest = Omit<RequestInit, "body"> & { body?: unknown }

export async function fetchJson<T>(url: string, init: JsonRequest = {}): Promise<T> {
  const { body, headers, ...rest } = init
  const response = await fetch(url, {
    ...rest,
    headers: body === undefined ? headers : { "Content-Type": "application/json", ...headers },
    body: body === undefined ? undefined : JSON.stringify(body),
  })

  if (!response.ok) {
    const payload = await response.json().catch(() => null)
    throw new ApiError(
      typeof payload?.message === "string" ? payload.message : response.statusText,
      response.status,
    )
  }

  return (await response.json()) as T
}
