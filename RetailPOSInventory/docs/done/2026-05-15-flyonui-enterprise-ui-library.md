# FlyonUI enterprise UI library & dashboard showcase

**Date:** 2026-05-15  
**Status:** Done

## Summary

Consolidated the SuperRetail ERP front-end design system on **FlyonUI 2.4** (Tailwind v4), with **light** and **black** themes only. All shared UI lives under `resources/js/Components/ui/`; legacy Breeze wrappers were removed in favor of a single import surface.

## Delivered

### Design system (`resources/js/Components/ui/`)

| Category | Components |
|----------|------------|
| Actions | `Button`, `Badge`, `Loading` |
| Forms | `Input`, `Textarea`, `Select`, `Checkbox`, `Radio`, `Switch`, `FileInput`, `Label`, `FieldError`, `FormField` |
| Layout | `Card`, `Divider`, `Stat`, `Drawer`, `Modal` (+ footer/actions) |
| Overlays | `Dropdown` (React-controlled, `--prevent-on-load-init`) |
| Data | `Table`, `Pagination`, `Tabs`, `Accordion`, `Breadcrumb` |
| Feedback | `Alert`, `Skeleton`, `Progress` |
| Chrome | `ThemeSwitcher`, `NavLink`, `ResponsiveNavLink` |

### Enterprise retail (`resources/js/Components/ui/enterprise/`)

- `PageHeader`, `FilterBar`, `SearchField`, `DataTableShell`
- `EmptyState`, `ConfirmDialog`
- `StatusBadge`, `MoneyText`, `QuantityText`
- Format helpers: `resources/js/lib/format.ts`

### Barrel exports

- `@/Components/ui` — all primitives and enterprise components
- `@/Components/index.ts` — re-exports UI + `ApplicationLogo`, `FlyonUIProvider`

### Theme & chrome styling

- FlyonUI plugin: `light` (default), `black` (`--prefersdark`) in `resources/css/app.css`
- Theme persistence: `lib/themes.ts`, `hooks/useFlyonTheme.ts`
- Chrome borders (sidebar right, header bottom): theme-aware OKLCH via `--enterprise-chrome-border`
  - Light: `oklch(52% 0.028 256.802)`
  - Black: `oklch(34% 0.025 256.802)`

### Dashboard

- `resources/js/Pages/Dashboard/ComponentShowcase.tsx` — live gallery of every custom component
- `resources/js/Pages/Dashboard.tsx` — hosts showcase in `AuthenticatedLayout`

### Removed duplicates

Deleted thin re-exports at `Components/` root: `PrimaryButton`, `SecondaryButton`, `DangerButton`, `TextInput`, `InputLabel`, `InputError`, `Checkbox`, `Modal`, `Dropdown`, `ThemeSwitcher`, `NavLink`, `ResponsiveNavLink`. Auth and profile pages import from `@/Components/ui`.

### Fixes

- Dropdown alignment: `top-full` + `end-0` / `start-0` (FlyonUI has no `dropdown-end` utility)
- FlyonUI `selectRadio` console error: skip JS init on React dropdowns; use `menuitem` instead of `menuitemradio` without `.group`

## Verification

- `npm run build` passes (TypeScript + Vite)
- Manual check: `/dashboard` showcase, theme toggle, modals/drawer/confirm on showcase page

## Usage

```tsx
import { Button, Input, PageHeader, DataTableShell, StatusBadge } from '@/Components/ui';
```

## References

- Source tree convention: `docs/07-ENTERPRISE-SOURCE-TREE.md` (§ Front-end, `Components/ui/`)
