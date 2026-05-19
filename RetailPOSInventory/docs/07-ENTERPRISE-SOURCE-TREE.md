# SuperRetail Enterprise — Target Source & Repository Tree

**Purpose:** Give engineering a **single structural standard** for where code and assets should live, aligned with:

| Source | How this tree uses it |
|--------|------------------------|
| `03-MODULE-BLUEPRINT.md` | Bounded contexts (Inventory, Purchase, Sales, POS, Loyalty, HR, Finance, Archiving) + cross-cutting (workflow, reporting, master governance). |
| `05-PROJECT-PLAN.md` | Workstreams WS1–WS11 and phased delivery ownership. |
| `06-MODULE-AND-DOCUMENTATION-PRIORITY.md` | Build sequence; use the same names under `app/Domain/` and `resources/js/`. |
| `02-MULTI-TENANCY-BLUEPRINT.md` | Platform vs tenant scope; hierarchy (tenant → region → location → register → shift). |
| `docs/ddl/mysql-schema.sql` | Table families mapped to domain folders (reference only — migrations remain Laravel’s concern). |

**Rules for this document**

- **No executable application code** — only directories and **representative file names** (empty shells or future stubs).
- Paths are **targets** for a growing codebase; not every file must exist on day one.
- **Stack assumption:** Laravel 13 (API / domain), React 19 + Inertia for HQ admin, MySQL InnoDB, multi-tenant SaaS.

---

## 1. Repository root (monolith + docs + optional satellite)

```
SuperRetailEnterpriseManagementSystemERP/
├── .editorconfig
├── .env.example
├── .gitattributes
├── .gitignore
├── artisan
├── composer.json
├── composer.lock
├── package.json
├── package-lock.json
├── phpunit.xml
├── vite.config.ts
├── tsconfig.json
├── README.md
│
├── docs/                                    # Product & engineering truth (keep authoritative)
│   ├── README.md
│   ├── 00-EXECUTIVE-BLUEPRINT.md
│   ├── 01-THEORY-AND-ARCHITECTURE.md
│   ├── 02-MULTI-TENANCY-BLUEPRINT.md
│   ├── 03-MODULE-BLUEPRINT.md
│   ├── 04-FLOWCHARTS.md
│   ├── 05-PROJECT-PLAN.md
│   ├── 06-MODULE-AND-DOCUMENTATION-PRIORITY.md
│   ├── 07-ENTERPRISE-SOURCE-TREE.md         # this file
│   ├── PROMPT.md
│   └── ddl/
│       └── mysql-schema.sql
│
├── app/
├── bootstrap/
├── config/
├── database/
├── public/
├── resources/
├── routes/
├── storage/
├── tests/
│
├── clients/                                 # optional: separate deliverable (POS offline) — align with 00 / 01
│   └── pos/
│       └── README.md                        # charter, sync protocol refs to docs/01–02
│
├── deploy/                                  # optional: IaC, env templates, runbooks (align with 05 WS11)
│   └── README.md
│
└── .github/                                 # optional: workflows, CODEOWNERS, issue templates
    └── workflows/
        └── README.md
```

---

## 2. Laravel `app/` — domain-first layout

**Principle:** Business logic is grouped by **bounded context** (see `03-MODULE-BLUEPRINT.md`). HTTP, console, and jobs **delegate** into these domains. Cross-cutting code lives under `app/Core/` and `app/Shared/`.

```
app/
├── Core/                                    # platform spine (WS1, tenancy, audit, IAM)
│   ├── Auth/
│   │   ├── Guards/
│   │   ├── Providers/
│   │   └── README.md
│   ├── Tenancy/
│   │   ├── Middleware/
│   │   ├── Resolvers/
│   │   ├── TenantContext.php
│   │   └── README.md
│   ├── Billing/
│   │   ├── README.md
│   │   └── SubscriptionSyncService.php
│   ├── Audit/
│   │   ├── AuditLogger.php
│   │   └── README.md
│   ├── Observability/
│   │   └── README.md
│   └── FeatureFlags/
│       └── README.md
│
├── Domain/                                  # bounded contexts — mirror 03 + 06 sequence naming
│   ├── Platform/                            # SaaS: plans, tenants, domains, subscriptions (DDL: plans, tenants, …)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Identity/                            # global users + tenant membership + RBAC (DDL: users, tenant_users, roles, …)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Organization/                      # WS2 — hierarchy (DDL: regions, locations, pos_registers, pos_shifts)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Catalog/                             # WS2 — merchandising masters (DDL: tax_codes, item_categories, items, item_uoms, …)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Inventory/                           # WS3 (DDL: inventory_lots, stock_ledger)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Purchase/                            # WS4 (DDL: vendors, purchase_orders, goods_receipts, purchase_invoices, …)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Sales/                               # WS5 (DDL: customers, sales_orders, sales_deliveries, sales_invoices, …)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Pos/                                 # WS6 (DDL: pos_tickets, pos_ticket_lines, pos_payments)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   ├── Sync/                            # idempotency, replay, snapshot contracts (see docs/01–02)
│   │   └── README.md
│   ├── Loyalty/                             # WS8 (DDL: loyalty_programs, loyalty_accounts, loyalty_ledger, gift_vouchers, promotions)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── HumanResources/                      # WS9 (DDL: employees, attendance_events, leave_requests, employee_loans)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Finance/                             # WS7 (DDL: gl_accounts, bank_accounts, bank_statement_lines, gl_journal_batches, gl_journal_lines)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   ├── Posting/                         # double-entry invariants, batch builders
│   │   └── README.md
│   ├── Archiving/                           # WS10 (DDL: documents + polymorphic links)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Policies/
│   │   ├── Services/
│   │   └── README.md
│   ├── Workflow/                            # cross-cutting X1 (approvals — seed in 06 seq 4b)
│   │   ├── Actions/
│   │   ├── Data/
│   │   ├── Models/
│   │   ├── Services/
│   │   └── README.md
│   ├── Reporting/                           # cross-cutting X3 + 06 seq 13 (operational + statutory packs)
│   │   ├── Queries/
│   │   ├── Exports/
│   │   └── README.md
│   └── Integrations/                        # 06 seq 15 — gateways, tax, e-invoicing adapters
│       ├── Contracts/
│       ├── PaymentGateways/
│       ├── Tax/
│       └── README.md
│
├── Http/                                    # thin transport — maps HTTP → Domain
│   ├── Controllers/
│   │   ├── Api/
│   │   │   └── V1/
│   │   │       ├── Platform/
│   │   │       ├── Identity/
│   │   │       ├── Organization/
│   │   │       ├── Catalog/
│   │   │       ├── Inventory/
│   │   │       ├── Purchase/
│   │   │       ├── Sales/
│   │   │       ├── Pos/
│   │   │       ├── Loyalty/
│   │   │       ├── HumanResources/
│   │   │       ├── Finance/
│   │   │       ├── Archiving/
│   │   │       ├── Workflow/
│   │   │       ├── Reporting/
│   │   │       └── Integrations/
│   │   └── Concerns/
│   ├── Middleware/
│   ├── Requests/
│   │   └── Api/
│   │       └── V1/
│   └── Resources/
│       └── Api/
│           └── V1/
│
├── Console/
│   └── Commands/
│       └── README.md
│
├── Jobs/
│   ├── Domain/
│   │   └── README.md                      # mirror context subfolders as needed
│   └── README.md
│
├── Events/
├── Listeners/
├── Policies/                                # optional: aggregate policies if not colocated in Domain/*/Policies
├── Providers/
│   └── AppServiceProvider.php
│
└── Exceptions/
    └── README.md
```

**Note:** Laravel may already ship `app/Models/` for Eloquent models. **Target standard:** move or alias models into `app/Domain/*/Models/` as each context matures; keep `app/Models/` only for transitional shared stubs if required.

---

## 3. Routes

```
routes/
├── web.php                                  # Inertia / Breeze / marketing as needed
├── api.php                                  # versioned include
├── console.php
└── api/
    └── v1.php                               # require nested route files per context if file grows large
```

---

## 4. Database layer (migrations, factories, seeders)

**Principle:** Migration **file names** already carry dates; optional subfolders group by context for human navigation (tooling must still autoload — use consistent prefixes).

```
database/
├── factories/
│   ├── Domain/
│   │   ├── Platform/
│   │   ├── Identity/
│   │   ├── Organization/
│   │   ├── Catalog/
│   │   ├── Inventory/
│   │   ├── Purchase/
│   │   ├── Sales/
│   │   ├── Pos/
│   │   ├── Loyalty/
│   │   ├── HumanResources/
│   │   ├── Finance/
│   │   └── Archiving/
│   └── README.md
├── migrations/
│   ├── README.md
│   └── (files: YYYY_MM_DD_HHMMSS_description.php — prefix by context in name, e.g. catalog_, inventory_, …)
├── seeders/
│   ├── DatabaseSeeder.php
│   ├── Domain/
│   │   ├── PlatformSeeder.php
│   │   ├── OrganizationSeeder.php
│   │   ├── CatalogSeeder.php
│   │   └── README.md
│   └── README.md
└── scripts/                                 # optional: one-off DBA helpers (not migrations)
    └── README.md
```

---

## 5. Front-end (React 19 + Inertia) — `resources/js/`

**Principle:** Mirror **Domain** names under `Pages/` and `features/` so imports and ownership stay obvious. **Folder casing matches Laravel Breeze + Inertia defaults:** page components live under **`Pages/`** (PascalCase) because `app.tsx` resolves `./Pages/${name}.tsx` via `import.meta.glob('./Pages/**/*.tsx')`. Shared chrome lives under **`Layouts/`** and **`Components/`** — do not rename those to lowercase without updating the Vite/Inertia bootstrap.

**Cross-stack conventions**

| Topic | Standard in this repo |
|--------|------------------------|
| Routing from React | **Ziggy** (`tightenco/ziggy`): named Laravel routes in TypeScript; regenerate types/output when `php artisan ziggy:generate` (or equivalent) is added to workflow. |
| Global props | Extend shared Inertia props in `HandleInertiaRequests` (backend); mirror shapes under `types/` (frontend). |
| Tenant / session | Prefer **Inertia shared props** + thin **`contexts/`** only when many nested consumers need the same data without prop drilling. |
| Forms & tables | **Domain feature folders** own wizards and data grids; **`Components/ui/`** holds design-system primitives (buttons, data table shell, dialog). |
| **FlyonUI themes** | **Only two built-in themes:** `light` (default), `black` (`--prefersdark`). Config: `@plugin "flyonui" { themes: light --default, black --prefersdark; }` in `resources/css/app.css`. Use exact FlyonUI tokens (no custom `@plugin "flyonui/theme"` overrides). Constants in `lib/themes.ts`; `<ThemeSwitcher />` uses sun (light) / moon (black). |
| SSR | **`ssr.tsx`** only required if **Inertia SSR** is enabled in `vite.config.ts` / `bootstrap/app.php`; otherwise omit or keep as a no-op stub until SSR is adopted. |
| Tests | **Vitest** + **Testing Library** colocated under `__tests__/` next to modules *or* under repo `tests/Frontend/` — pick one team-wide. |

```
resources/
├── css/
│   └── app.css                              # Tailwind entry; imported from app.tsx
│
├── js/                                      # Vite root for TS/React (see vite.config.ts)
│   ├── app.tsx                              # client createInertiaApp + createRoot
│   ├── bootstrap.ts                         # axios defaults, CSRF, Echo (if used)
│   ├── ssr.tsx                              # optional: Inertia SSR entry when enabled
│   ├── ziggy.js                             # optional: generated route helpers (not committed if CI generates)
│   │
│   ├── types/
│   │   ├── index.d.ts                       # PageProps, shared models, Ziggy augmentation
│   │   ├── global.d.ts
│   │   ├── vite-env.d.ts
│   │   ├── inertia.d.ts                     # optional: module augmentation for @inertiajs/react
│   │   └── domain/                          # optional: per-context prop + DTO shapes (catalog.ts, finance.ts, …)
│   │
│   ├── config/
│   │   ├── app.ts                           # VITE_* reads, feature toggles for UI-only behavior
│   │   └── constants.ts                     # pagination defaults, date formats, empty-state copy keys
│   │
│   ├── lib/
│   │   ├── themes.ts                        # FlyonUI theme ids: light | black (official list)
│   │   ├── flyonui.ts                       # load + autoInit FlyonUI JS
│   │   ├── inertia.ts                       # optional: helpers around router.visit, preserveScroll
│   │   ├── http.ts                          # optional: typed fetch wrapper for non-Inertia JSON APIs
│   │   └── README.md
│   │
│   ├── hooks/
│   │   └── useFlyonTheme.ts                 # read/write persisted data-theme on <html>
│   │
│   ├── utils/
│   │   ├── cn.ts                            # className merge helper (typical with Tailwind)
│   │   ├── format.ts                        # money, dates, quantities (locale-aware later)
│   │   └── README.md
│   │
│   ├── schemas/                             # optional: Zod (or similar) per form; mirror server rules
│   │   ├── catalog/
│   │   ├── inventory/
│   │   ├── purchase/
│   │   ├── sales/
│   │   ├── finance/
│   │   └── README.md
│   │
│   ├── hooks/                               # cross-page React hooks (not tied to one feature folder)
│   │   ├── useDebounce.ts
│   │   ├── useLocalStorage.ts
│   │   ├── usePermissions.ts                # derives abilities from shared props / roles
│   │   └── README.md
│   │
│   ├── contexts/
│   │   ├── TenantContext.tsx                # optional: if not using only Inertia shared props
│   │   └── README.md
│   │
│   ├── providers/
│   │   └── AppProviders.tsx                 # optional: wraps QueryClient, i18n, theme
│   │
│   ├── Layouts/                             # Breeze — shell for authenticated vs guest
│   │   ├── AuthenticatedLayout.tsx
│   │   ├── GuestLayout.tsx
│   │   └── Partials/
│   │       ├── ApplicationLogo.tsx          # optional: move from Components if preferred
│   │       ├── NavMain.tsx                  # primary sidebar / top nav by domain
│   │       ├── NavUserMenu.tsx
│   │       └── Breadcrumbs.tsx
│   │
│   ├── Components/                          # Breeze — reusable presentational pieces
│   │   ├── ui/                              # target: primitives (Button, Input, Modal, DataTable)
│   │   │   ├── Button.tsx
│   │   │   ├── Input.tsx
│   │   │   ├── Modal.tsx
│   │   │   ├── DataTableShell.tsx
│   │   │   └── README.md
│   │   ├── ApplicationLogo.tsx              # existing Breeze; may alias re-export from ui/
│   │   ├── DangerButton.tsx
│   │   ├── Dropdown.tsx
│   │   ├── InputError.tsx
│   │   ├── InputLabel.tsx
│   │   ├── Modal.tsx
│   │   ├── NavLink.tsx
│   │   ├── PrimaryButton.tsx
│   │   ├── ResponsiveNavLink.tsx
│   │   ├── SecondaryButton.tsx
│   │   ├── TextInput.tsx
│   │   ├── Checkbox.tsx
│   │   └── README.md
│   │
│   ├── Pages/                               # Inertia pages — path = route name segments (PascalCase dirs)
│   │   ├── Welcome.tsx
│   │   ├── Dashboard.tsx
│   │   │
│   │   ├── Auth/                            # Breeze auth screens
│   │   │   ├── Login.tsx
│   │   │   ├── Register.tsx
│   │   │   ├── ForgotPassword.tsx
│   │   │   ├── ResetPassword.tsx
│   │   │   ├── ConfirmPassword.tsx
│   │   │   └── VerifyEmail.tsx
│   │   │
│   │   ├── Profile/                         # Breeze account
│   │   │   ├── Edit.tsx
│   │   │   └── Partials/
│   │   │       ├── DeleteUserForm.tsx
│   │   │       ├── UpdatePasswordForm.tsx
│   │   │       └── UpdateProfileInformationForm.tsx
│   │   │
│   │   ├── Errors/                          # target: optional custom error pages (404/503) via Inertia
│   │   │   ├── NotFound.tsx
│   │   │   └── ServiceUnavailable.tsx
│   │   │
│   │   ├── Platform/                        # SaaS admin (plans, tenants, domains, billing UI)
│   │   │   └── README.md
│   │   ├── Identity/                        # users, roles, invites (tenant-scoped)
│   │   │   └── README.md
│   │   ├── Organization/                    # regions, locations, registers, shifts
│   │   │   └── README.md
│   │   ├── Catalog/                         # items, categories, barcodes, tax hooks
│   │   │   └── README.md
│   │   ├── Inventory/                       # stock, lots, ledger, adjustments, stocktake
│   │   │   └── README.md
│   │   ├── Purchase/                        # vendors, PO, GRN, AP invoice
│   │   │   └── README.md
│   │   ├── Sales/                           # CRM, SO, delivery, AR invoice
│   │   │   └── README.md
│   │   ├── Pos/                             # HQ views of tickets/shifts (lane client lives under clients/pos)
│   │   │   └── README.md
│   │   ├── Loyalty/                         # programs, rules, vouchers, ledger
│   │   │   └── README.md
│   │   ├── HumanResources/                  # employees, attendance, leave, loans
│   │   │   └── README.md
│   │   ├── Finance/                         # COA, journals, bank rec, ageing
│   │   │   └── README.md
│   │   ├── Archiving/                       # documents, attachments, retention
│   │   │   └── README.md
│   │   ├── Workflow/                        # approvals inbox, matrix admin
│   │   │   └── README.md
│   │   ├── Reporting/                       # operational + statutory packs (mostly read)
│   │   │   └── README.md
│   │   └── Integrations/                    # adapter health, webhooks, credentials UI (guarded)
│   │       └── README.md
│   │
│   ├── features/                            # non-route modules: compose into Pages/* (kebab-case dirs OK)
│   │   ├── platform/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── identity/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── organization/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── catalog/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── inventory/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── purchase/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── sales/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── pos/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── loyalty/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── human-resources/                 # kebab-case to match URL style; maps to HumanResources pages
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── finance/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── archiving/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── workflow/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── reporting/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   ├── integrations/
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── README.md
│   │   └── README.md
│   │
│   ├── locales/                             # optional: i18n JSON/TS namespaces (en, ar, …)
│   │   └── en/
│   │       └── README.md
│   │
│   └── __tests__/                           # optional: Vitest colocated integration tests
│       ├── setup.ts
│       └── README.md
│
├── images/                                  # optional: static raster/svg not processed as modules
│   └── README.md
│
└── views/
    └── app.blade.php                        # Inertia root + @vite / @inertiaHead
```

**`Pages/` vs `features/`**

- **`Pages/*`:** one default export per **Inertia page name** Laravel returns (`Inertia::render('Catalog/Items/Index', …)` → `Pages/Catalog/Items/Index.tsx`). Keep pages thin: layout + compose sections from `features/`.
- **`features/*`:** **no** default export requirement; houses **DataGrid**, **FilterBar**, **line editors**, and **useXQuery**-style hooks. Import into pages as `@/features/catalog/...` if you add a TS path alias in `tsconfig.json`.

**Imports alias (recommended)**

Define in `tsconfig.json` (example paths only — not code):

- `@/` → `resources/js/`
- `@/features/` → `resources/js/features/`
- `@/components/` → `resources/js/Components/`

**Security / tenancy UI**

- Never put **secrets** in `config/app.ts`; only **public** `VITE_*` flags.
- **Tenant-scoped menu** should be driven by **server** shared props + policies, not client-only flags.

---


## 6. Tests

```
tests/
├── TestCase.php
├── Unit/
│   ├── Core/
│   ├── Domain/
│   │   ├── Platform/
│   │   ├── Identity/
│   │   ├── Organization/
│   │   ├── Catalog/
│   │   ├── Inventory/
│   │   ├── Purchase/
│   │   ├── Sales/
│   │   ├── Pos/
│   │   ├── Loyalty/
│   │   ├── HumanResources/
│   │   ├── Finance/
│   │   ├── Archiving/
│   │   ├── Workflow/
│   │   └── Integrations/
│   └── README.md
├── Feature/
│   ├── Api/
│   │   └── V1/
│   │       └── (mirror Http/Controllers/Api/V1/)
│   └── Web/
│       └── README.md
└── Concerns/
    └── TenantScaffolding.php                # name illustrative — tenant-aware test helpers
```

---

## 7. Config, bootstrap, public (abbreviated)

```
bootstrap/
├── app.php
└── providers.php

config/
├── app.php
├── auth.php
├── database.php
├── tenancy.php                              # target: centralize tenant resolution config (optional file)
├── queue.php
├── filesystems.php
└── (other Laravel config files)

public/
├── index.php
├── favicon.ico
└── build/                                   # Vite build output

storage/
├── app/
├── framework/
└── logs/
```

---

## 8. DDL → domain folder map (from `docs/ddl/mysql-schema.sql`)

Use this table when naming migrations, models, and API namespaces.

| DDL tables (group) | Primary `app/Domain/` home |
|--------------------|----------------------------|
| `plans`, `tenants`, `tenant_domains`, `tenant_subscriptions` | `Platform/` |
| `users`, `tenant_users`, `roles`, `permissions`, `role_permissions`, `tenant_user_roles`, `audit_logs` | `Identity/` (+ `Core/Audit` for infrastructure) |
| `tax_codes`, `regions`, `locations`, `pos_registers`, `pos_shifts` | `Organization/` (tax codes may split to `Catalog/` if merchandising-owned — document in ADR) |
| `item_categories`, `vendors`, `items`, `item_uoms`, `item_barcodes`, `item_images`, `item_groups`, `item_group_items` | `Catalog/` (`vendors` also strongly tied to `Purchase/` — **either** pick one home **or** use `Catalog/` for master row and `Purchase/` for purchasing behavior) |
| `inventory_lots`, `stock_ledger` | `Inventory/` |
| `purchase_orders`, `purchase_order_lines`, `goods_receipts`, `goods_receipt_lines`, `purchase_invoices`, `purchase_invoice_lines`, `purchase_invoice_goods_receipts` | `Purchase/` |
| `customers`, `sales_orders`, `sales_order_lines`, `sales_deliveries`, `sales_delivery_lines`, `sales_invoices`, `sales_invoice_lines` | `Sales/` |
| `pos_tickets`, `pos_ticket_lines`, `pos_payments` | `Pos/` |
| `loyalty_programs`, `loyalty_accounts`, `loyalty_ledger`, `gift_vouchers`, `promotions` | `Loyalty/` |
| `employees`, `attendance_events`, `leave_requests`, `employee_loans` | `HumanResources/` |
| `gl_accounts`, `bank_accounts`, `bank_statement_lines`, `gl_journal_batches`, `gl_journal_lines` | `Finance/` |
| `documents` | `Archiving/` |

Laravel framework tables (`cache`, `jobs`, `sessions`, etc.) stay **outside** domain folders — treat as infrastructure.

---

## 9. How to use with `06-MODULE-AND-DOCUMENTATION-PRIORITY.md`

When starting a **sequence step** (e.g. seq 6 Purchase):

1. Open the matching `app/Domain/Purchase/` subtree and `resources/js/pages/Purchase/` (and `features/purchase/`).
2. Add API routes under `routes/api/v1.php` in a `Purchase` group.
3. Add `tests/Feature/Api/V1/Purchase/` and `tests/Unit/Domain/Purchase/`.
4. Log schema intent against `docs/ddl/mysql-schema.sql`; extend DDL doc when the canonical model changes.

---

## 10. Change control

When the **canonical DDL** or **context map** changes, update **this file** and `06-MODULE-AND-DOCUMENTATION-PRIORITY.md` cross-references so onboarding stays one-click.

---

*Structural reference only. No application source code.*
