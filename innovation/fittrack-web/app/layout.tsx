import type { Metadata } from "next"
import "./globals.css"
import { DM_Sans } from "next/font/google"
import { AppSidebar } from "@/components/app-sidebar"
import { DbBadge } from "@/components/db-badge"
import { SidebarInset, SidebarProvider, SidebarTrigger } from "@/components/ui/sidebar"
import { Separator } from "@/components/ui/separator"
import { cn } from "@/lib/utils"
import { Providers } from "./providers"

const font = DM_Sans({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
})

export const metadata: Metadata = {
  title: "FitTrack Operations",
  description: "Live dashboard on the FitTrack Oracle PDB",
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className={cn("min-h-screen antialiased", font.className)}>
        <Providers>
          <SidebarProvider>
            <AppSidebar />
            <SidebarInset>
              <header className="flex h-14 shrink-0 items-center gap-3 border-b px-4 md:px-6">
                <SidebarTrigger  />
                <Separator orientation="vertical" className="h-5" />
                <p className="hidden text-sm font-medium sm:block">FitTrack Admin Dashboard</p>
                <div className="ml-auto">
                  <DbBadge />
                </div>
              </header>
              <div className="mx-auto w-full max-w-6xl px-6 py-8">{children}</div>
            </SidebarInset>
          </SidebarProvider>
        </Providers>
      </body>
    </html>
  )
}
