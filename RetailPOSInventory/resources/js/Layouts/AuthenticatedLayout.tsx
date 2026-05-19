import ApplicationLogo from "@/Components/ApplicationLogo";
import { Dropdown, ThemeSwitcher } from "@/Components/ui";
import {
    LayoutDashboard,
    lucideIconClass,
    lucideIconProps,
    Menu,
    PanelLeftClose,
    PanelLeftOpen,
    type LucideIcon,
    X,
} from "@/lib/icons";
import { Link, usePage } from "@inertiajs/react";
import { PropsWithChildren, useCallback, useEffect, useState } from "react";

const SIDEBAR_STORAGE_KEY = "superretail.sidebarCollapsed";
const SIDEBAR_EXPANDED_W = "w-[15.5rem]"; /* 248px */
const SIDEBAR_COLLAPSED_W = "w-[4.75rem]"; /* 76px */
const MAIN_OFFSET_EXPANDED = "md:ml-[15.5rem]";
const MAIN_OFFSET_COLLAPSED = "md:ml-[4.75rem]";

export type BreadcrumbItem = {
    label: string;
    href?: string;
};

function cn(...parts: Array<string | false | undefined>): string {
    return parts.filter(Boolean).join(" ");
}

function initialsFromName(name: string): string {
    const parts = name.trim().split(/\s+/).filter(Boolean);
    if (parts.length === 0) {
        return "?";
    }
    if (parts.length === 1) {
        return parts[0].slice(0, 2).toUpperCase();
    }
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
}

const appBrandName =
    (import.meta.env.VITE_APP_NAME as string | undefined) ?? "Laravel";

type NavItem = {
    label: string;
    href: string;
    routePattern: string;
    icon: LucideIcon;
};

function SidebarNavLink({
    item,
    active,
    collapsed,
    onNavigate,
}: {
    item: NavItem;
    active: boolean;
    collapsed: boolean;
    onNavigate?: () => void;
}) {
    const Icon = item.icon;
    const baseClass = cn(
        "enterprise-nav-item",
        active ? "enterprise-nav-item-active" : "enterprise-nav-item-inactive",
        collapsed
            ? "mx-auto h-10 w-10 justify-center gap-0 px-0"
            : "px-3 py-2.5",
    );

    const iconClass = cn(
        lucideIconClass,
        active ? "text-white" : "text-[#705cfc]",
    );

    return (
        <Link
            href={item.href}
            onClick={onNavigate}
            className={baseClass}
            title={collapsed ? item.label : undefined}
        >
            <Icon className={iconClass} {...lucideIconProps} />
            {!collapsed && <span className="truncate">{item.label}</span>}
        </Link>
    );
}

export default function AuthenticatedLayout({
    children,
    breadcrumbs = [],
}: PropsWithChildren<{
    breadcrumbs?: BreadcrumbItem[];
}>) {
    const user = usePage().props.auth.user;
    const [sidebarCollapsed, setSidebarCollapsed] = useState(false);
    const [mobileSidebarOpen, setMobileSidebarOpen] = useState(false);

    useEffect(() => {
        if (typeof window === "undefined") {
            return;
        }
        setSidebarCollapsed(
            window.localStorage.getItem(SIDEBAR_STORAGE_KEY) === "1",
        );
    }, []);

    const toggleSidebarCollapsed = useCallback(() => {
        setSidebarCollapsed((prev) => {
            const next = !prev;
            window.localStorage.setItem(SIDEBAR_STORAGE_KEY, next ? "1" : "0");
            return next;
        });
    }, []);

    const closeMobileSidebar = useCallback(() => {
        setMobileSidebarOpen(false);
    }, []);

    const navItems: NavItem[] = [
        {
            label: "Dashboard",
            href: route("dashboard"),
            routePattern: "dashboard",
            icon: LayoutDashboard,
        },
    ];

    const collapsed = sidebarCollapsed && !mobileSidebarOpen;
    const sidebarWidthClass = collapsed
        ? SIDEBAR_COLLAPSED_W
        : SIDEBAR_EXPANDED_W;
    const mainOffsetClass = collapsed
        ? MAIN_OFFSET_COLLAPSED
        : MAIN_OFFSET_EXPANDED;

    const headerTitle =
        breadcrumbs.length > 0
            ? breadcrumbs[breadcrumbs.length - 1].label
            : "Workspace";

    return (
        <div className="enterprise-shell flex min-h-screen">
            {mobileSidebarOpen ? (
                <button
                    type="button"
                    className="fixed inset-0 z-40 bg-brand-900/20 md:hidden"
                    aria-label="Close navigation"
                    onClick={closeMobileSidebar}
                />
            ) : null}

            {/* Full-height sidebar */}
            <aside
                className={cn(
                    "enterprise-sidebar fixed inset-y-0 left-0 z-50 flex flex-col",
                    sidebarWidthClass,
                    mobileSidebarOpen
                        ? "translate-x-0"
                        : "-translate-x-full md:translate-x-0",
                )}
            >
                <div className="flex flex-col gap-4 p-3">
                    {/* Brand block */}
                    <Link
                        href={route("dashboard")}
                        onClick={closeMobileSidebar}
                        className={cn(
                            "enterprise-sidebar-brand flex items-center text-[#705cfc] hover:opacity-90 focus:outline-none focus-visible:ring-2 focus-visible:ring-[#705cfc]",
                            collapsed
                                ? "mx-auto h-10 w-10 justify-center rounded-xl p-0 "
                                : "gap-3 px-3 py-1 ",
                        )}
                        title={collapsed ? appBrandName : undefined}
                    >
                        <ApplicationLogo
                            className={cn(
                                "shrink-0 fill-current",
                                collapsed ? "h-7 w-7" : "h-8 w-8",
                            )}
                        />
                        {!collapsed && (
                            <span className="truncate text-xl font-semibold leading-tight text-violet-500-400 uppercase">
                                {appBrandName}
                            </span>
                        )}
                    </Link>

                    {/* Navigation */}
                    <nav
                        className="flex flex-col gap-1"
                        aria-label="Main navigation"
                    >
                        {!collapsed && (
                            <p className="px-3 pb-1 text-xs font-medium uppercase tracking-wide text-[#705cfc]/60">
                                Platform
                            </p>
                        )}
                        {navItems.map((item) => (
                            <SidebarNavLink
                                key={item.label}
                                item={item}
                                active={Boolean(
                                    route().current(item.routePattern),
                                )}
                                collapsed={collapsed}
                                onNavigate={closeMobileSidebar}
                            />
                        ))}
                    </nav>
                </div>
            </aside>

            {/* Main column: header + content (sits beside sidebar) */}
            <div
                className={cn(
                    "flex min-h-screen min-w-0 flex-1 flex-col",
                    mainOffsetClass,
                )}
            >
                <header className="enterprise-header sticky top-0 z-30 px-3 sm:px-4 lg:px-6">
                    <button
                        type="button"
                        className="enterprise-header-btn md:hidden"
                        onClick={() =>
                            mobileSidebarOpen
                                ? closeMobileSidebar()
                                : setMobileSidebarOpen(true)
                        }
                        aria-label={
                            mobileSidebarOpen
                                ? "Close navigation"
                                : "Open navigation"
                        }
                    >
                        {mobileSidebarOpen ? (
                            <X
                                className={lucideIconClass}
                                {...lucideIconProps}
                            />
                        ) : (
                            <Menu
                                className={lucideIconClass}
                                {...lucideIconProps}
                            />
                        )}
                    </button>

                    <button
                        type="button"
                        className="enterprise-header-btn hidden md:flex"
                        onClick={toggleSidebarCollapsed}
                        aria-label={
                            collapsed ? "Expand sidebar" : "Collapse sidebar"
                        }
                    >
                        {collapsed ? (
                            <PanelLeftOpen
                                className={lucideIconClass}
                                {...lucideIconProps}
                            />
                        ) : (
                            <PanelLeftClose
                                className={lucideIconClass}
                                {...lucideIconProps}
                            />
                        )}
                    </button>

                    <div className="min-w-0 flex-1 px-2 md:px-3">
                        {breadcrumbs.length > 1 ? (
                            <nav
                                className="flex min-w-0 items-center gap-1.5 text-sm"
                                aria-label="Breadcrumb"
                            >
                                {breadcrumbs.map((crumb, index) => {
                                    const isLast =
                                        index === breadcrumbs.length - 1;
                                    return (
                                        <span
                                            key={`${crumb.label}-${index}`}
                                            className="flex min-w-0 items-center gap-1.5"
                                        >
                                            {index > 0 && (
                                                <span
                                                    className="text-brand-200"
                                                    aria-hidden
                                                >
                                                    /
                                                </span>
                                            )}
                                            {!isLast && crumb.href ? (
                                                <Link
                                                    href={crumb.href}
                                                    className="truncate font-medium text-brand-600 hover:text-brand-700"
                                                >
                                                    {crumb.label}
                                                </Link>
                                            ) : (
                                                <span
                                                    className={cn(
                                                        "truncate",
                                                        isLast
                                                            ? "font-semibold text-brand-900"
                                                            : "font-medium text-brand-600",
                                                    )}
                                                >
                                                    {crumb.label}
                                                </span>
                                            )}
                                        </span>
                                    );
                                })}
                            </nav>
                        ) : (
                            <h1 className="truncate text-base font-semibold text-brand-900">
                                {headerTitle}
                            </h1>
                        )}
                    </div>

                    <div className="flex shrink-0 items-center gap-2">
                        <ThemeSwitcher />

                        <Dropdown>
                            <Dropdown.Trigger>
                                <button
                                    type="button"
                                    className="btn btn-circle btn-primary btn-sm text-xs font-semibold uppercase"
                                    title={user.name}
                                    aria-label={`Account menu for ${user.name}`}
                                    aria-haspopup="true"
                                >
                                    {initialsFromName(user.name)}
                                </button>
                            </Dropdown.Trigger>
                            <Dropdown.Content align="right" width="48">
                                <li className="border-b border-base-200 px-4 py-3">
                                    <div className="truncate text-sm font-medium text-base-content">
                                        {user.name}
                                    </div>
                                    <div className="truncate text-xs text-base-content/70">
                                        {user.email}
                                    </div>
                                </li>
                                <Dropdown.Link href={route("profile.edit")}>
                                    Profile
                                </Dropdown.Link>
                                <Dropdown.Link
                                    href={route("logout")}
                                    method="post"
                                    as="button"
                                >
                                    Log out
                                </Dropdown.Link>
                            </Dropdown.Content>
                        </Dropdown>
                    </div>
                </header>

                <main className="flex min-h-0 flex-1 flex-col">
                    <div className="enterprise-main-canvas min-h-[calc(100vh-3.5rem)] flex-1">
                        {children}
                    </div>
                </main>
            </div>
        </div>
    );
}
