"use client"

import { useQuery } from "@tanstack/react-query"
import { Badge } from "@/components/ui/badge"
import { fetchJson } from "@/lib/api-client"
import { keys } from "@/lib/query-keys"
import type { ConnectionInfo } from "@/lib/types"

function useConnection() {
  return useQuery({
    queryKey: keys.connection,
    queryFn: () => fetchJson<ConnectionInfo>("/api/connection"),
    staleTime: Infinity,
    retry: 0,
  })
}

export function DbBadge() {
  const { data, isPending } = useConnection()

  if (isPending) {
    return (
      <Badge variant="outline" className="font-mono text-[11px] opacity-60">
        connecting…
      </Badge>
    )
  }

  if (!data) {
    return <Badge variant="destructive">database unreachable</Badge>
  }

  return (
    <Badge variant="outline" className="font-mono text-[11px]">
      {data.PDB} · {data.LOGIN_USER}
    </Badge>
  )
}
