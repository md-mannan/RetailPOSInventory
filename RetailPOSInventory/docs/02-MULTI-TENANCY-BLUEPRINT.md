# Multi-Tenancy Blueprint — SuperRetail SaaS

## 1. Tenant Lifecycle

```mermaid
stateDiagram-v2
  [*] --> Provisioned: Signup / contract
  Provisioned --> Active: Billing OK + admin onboarded
  Active --> Suspended: Payment / policy breach
  Suspended --> Active: Remediation
  Active --> Archived: Contract end + retention window
  Archived --> Purged: Legal retention satisfied
```

## 2. Tenant Resolution (Request Path)

Every HTTP request must resolve **exactly one tenant context** before accessing business logic.

```mermaid
flowchart LR
  R[Incoming request] --> H{Host / domain map}
  H -->|subdomain| T1[Resolve tenant by subdomain]
  H -->|custom domain| T2[Resolve tenant by domain table]
  H -->|path prefix| T3[Optional: /t/{slug}]
  T1 --> C[Attach TenantContext]
  T2 --> C
  T3 --> C
  C --> A[AuthN / AuthZ with tenant scope]
  A --> B[Controllers / services]
```

**Rules**

- **No** business query without an attached `tenant_id` (enforced by architectural convention and code review).
- **Super-admin** (platform operator) uses a **separate** console with explicit tenant impersonation and full audit.

## 3. Data Model Boundaries

### 3.1 Global vs Tenant-Scoped

| Data class | Scope | Examples |
|------------|-------|----------|
| Platform | Global | Region list, gateway templates, system jobs |
| Tenant | Isolated | COA, items, vendors, stores, users, transactions |
| Shared reference (optional) | Read-only global | ISO country codes (not tenant-editable) |

### 3.2 Hierarchy

```mermaid
flowchart TB
  TEN[Tenant / Retailer]
  REG[Region / Country entity]
  STR[Store / Shop]
  WH[Warehouse / DC]
  POS[POS register / terminal]
  SHF[Shift]
  TEN --> REG
  REG --> STR
  TEN --> WH
  STR --> POS
  POS --> SHF
```

## 4. POS Store & Sync Blueprint

### 4.1 Master Data Down, Transactions Up

```mermaid
flowchart TB
  subgraph Cloud["Cloud — MySQL"]
    M[Items, prices, tax, promos]
    T[Sales, shifts, inventory movements]
  end
  subgraph Store["Store LAN / device"]
    P[POS app]
    L[Local queue + cache]
  end
  M -->|scheduled delta sync| L
  L -->|idempotent upload| T
```

### 4.2 Conflict Classes (Theory)

| Conflict | Resolution principle |
|----------|---------------------|
| Duplicate sale replay | Idempotency keys |
| Price changed mid-shift | Sale stores **price snapshot** |
| Stock insufficient at post | Business rule: backorder / manager override / cancel line |

## 5. Billing & Entitlements (SaaS)

Conceptual entities: **Plan**, **Subscription**, **Seat / store pack**, **Feature flag**. Tenants are **entitled** to modules (e.g., HR, advanced forecasting) independent of data existence.

```mermaid
erDiagram
  TENANT ||--o{ SUBSCRIPTION : has
  PLAN ||--o{ SUBSCRIPTION : defines
  TENANT ||--o{ ENTITLEMENT : grants
  FEATURE ||--o{ ENTITLEMENT : toggles
```

## 6. Security Isolation Checklist (Design-Level)

- Row-level logical isolation via `tenant_id` on all tenant tables.
- Unique constraints are **composite** with `tenant_id` (e.g., SKU uniqueness per tenant).
- File object keys are namespaced by tenant.
- Background jobs always carry `tenant_id` in payload.
- Cross-tenant reporting only in **platform** schema with strict controls.

## 7. Migration Between Tiers

**Lift** from shared schema to dedicated DB is a **controlled migration**: freeze writes, bulk copy, verify checksums, flip DNS, resume. Document runbooks separately from this blueprint.

---

This blueprint is **documentation only**; DDL lives in `docs/ddl/mysql-schema.sql`.
