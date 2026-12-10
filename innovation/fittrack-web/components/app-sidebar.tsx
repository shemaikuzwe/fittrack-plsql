"use client"

import Image from "next/image"
import Link from "next/link"
import { usePathname } from "next/navigation"
import { HugeiconsIcon, type IconSvgElement } from "@hugeicons/react"
import {
  Analytics01Icon,
  Audit01Icon,
  CalendarCheckIn01Icon,
  CreditCardIcon,
  DashboardSquare01Icon,
  Payment01FreeIcons,
  Payment02Icon,
  SubscriptFreeIcons,
  SubscriptIcon,
  UserMultipleIcon,
} from "@hugeicons/core-free-icons"
import {
  Sidebar,
  SidebarContent,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarRail,
} from "@/components/ui/sidebar"
import { cn } from "@/lib/utils"

type NavItem = {
  title: string
  href: string
  icon: IconSvgElement
}

const groups: { label: string; items: NavItem[] }[] = [
  {
    label: "Analytics",
    items: [
      { title: "Dashboard", href: "/", icon: DashboardSquare01Icon },
      { title: "Analytics", href: "/analytics", icon: Analytics01Icon },
    ],
  },
  {
    label: "Customers",
    items: [
      { title: "Customers", href: "/customers", icon: UserMultipleIcon },
      { title: "Attendance", href: "/attendance", icon: CalendarCheckIn01Icon },     
    ],
  },
  {
    label: "Subscriptions",
    items: [
      { title: "Subscriptions", href: "/subscriptions",icon:Payment02Icon },
      {title:"Payments",href:"/payments",icon:Payment01FreeIcons}
    ]
  },
  {
    label: "Security",
    items: [
      { title: "Audit logs", href: "/audit", icon: Audit01Icon },
    ],
  },
]

function isActivePath(pathname: string, href: string) {
  return href === "/" ? pathname === "/" : pathname === href || pathname.startsWith(`${href}/`)
}

export function AppSidebar() {
  const pathname = usePathname()

  return (
    <Sidebar collapsible="icon">
      <SidebarHeader className="px-3 pt-4 pb-2 group-data-[collapsible=icon]:px-0">
        <Link
          href="/"
          className="flex items-center gap-2.5 px-1 group-data-[collapsible=icon]:justify-center group-data-[collapsible=icon]:px-0"
        >
          <Image
            src="/logo-mark.png"
            alt=""
            width={512}
            height={384}
            priority
            className="h-8 w-auto shrink-0 group-data-[collapsible=icon]:h-6"
          />
          <span className="min-w-0 group-data-[collapsible=icon]:hidden">
            <span className="block text-[17px] leading-none font-bold tracking-tight">
              FitTrack
            </span>
            <span className="text-muted-foreground mt-1 block text-[9px] leading-none font-semibold tracking-[0.18em] uppercase">
              Gym membership
            </span>
          </span>
        </Link>
      </SidebarHeader>

      <SidebarContent>
        {groups.map((group) => (
          <SidebarGroup key={group.label}>
            <SidebarGroupLabel className="text-muted-foreground h-7 px-2 text-[10px] font-semibold tracking-[0.14em] uppercase">
              {group.label}
            </SidebarGroupLabel>
            <SidebarGroupContent>
              <SidebarMenu>
                {group.items.map((item) => {
                  const active = isActivePath(pathname, item.href)
                  return (
                    <SidebarMenuItem key={item.href}>
                      <SidebarMenuButton
                        asChild
                        isActive={active}
                        tooltip={item.title}
                        className={cn(
                          "h-9 gap-2.5 rounded-md px-2.5 font-medium",
                          "data-[active=true]:bg-sidebar-active data-[active=true]:text-sidebar-foreground",
                          "data-[active=true]:ring-sidebar-border data-[active=true]:shadow-[0_1px_2px_rgb(16_24_40/0.06)] data-[active=true]:ring-1",
                        )}
                      >
                        <Link href={item.href}>
                          <HugeiconsIcon
                            icon={item.icon}
                            strokeWidth={1.7}
                            className={cn(
                              "text-muted-foreground size-4",
                              active && "text-brand-orange",
                            )}
                          />
                          <span>{item.title}</span>
                        </Link>
                      </SidebarMenuButton>
                    </SidebarMenuItem>
                  )
                })}
              </SidebarMenu>
            </SidebarGroupContent>
          </SidebarGroup>
        ))}
      </SidebarContent>

      <SidebarRail />
    </Sidebar>
  )
}
