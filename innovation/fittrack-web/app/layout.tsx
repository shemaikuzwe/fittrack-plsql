import type { Metadata } from "next"
import Link from "next/link"
import "./globals.css"
import { DbBadge } from "@/components/db-badge"
import { DM_Sans } from "next/font/google";
import { cn } from "@/lib/utils";
import { Providers } from "./providers"

const font = DM_Sans({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
});

export const metadata: Metadata = {
  title: "FitTrack Operations",
  description: "Live dashboard on the FitTrack Oracle PDB",
}

const links = [
  { href: "/", label: "Dashboard" },
  { href: "/payments", label: "Record payment" },
  { href: "/audit", label: "Audit log" },
]

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className={cn("min-h-screen antialiased",font.className)}>
        <Providers>
          <header className="border-b">
            <div className="mx-auto flex h-14 max-w-6xl items-center justify-between gap-4 px-6">
              <div className="flex items-center gap-6">
                <Link href="/" className="font-semibold tracking-tight">
                  FitTrack
                </Link>
                <nav className="flex items-center gap-1">
                  {links.map((link) => (
                    <Link
                      key={link.href}
                      href={link.href}
                      className="text-muted-foreground hover:bg-accent hover:text-accent-foreground rounded-md px-3 py-1.5 text-sm"
                    >
                      {link.label}
                    </Link>
                  ))}
                </nav>
              </div>
              <DbBadge />
            </div>
          </header>
          <main className="mx-auto max-w-6xl px-6 py-8">{children}</main>
        </Providers>
      </body>
    </html>
  )
}
