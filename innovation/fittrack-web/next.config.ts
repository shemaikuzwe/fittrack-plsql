import type { NextConfig } from "next"

const nextConfig: NextConfig = {
  serverExternalPackages: ["oracledb"],
  agentRules: false,
  experimental: { agentUpgrade: false },
}

export default nextConfig
