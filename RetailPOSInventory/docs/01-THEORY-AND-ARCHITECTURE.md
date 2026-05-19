# SuperRetail Enterprise — Theory & Architecture

## 1. Purpose

**SuperRetail Enterprise** is a **cloud administrative platform** plus a **Windows-oriented POS** experience for specialty retail (approximately **5–500 stores**). The SaaS layer delivers **multi-tenant** isolation so each retailer (tenant) operates as a logically separate organization while sharing platform infrastructure.

## 2. Problem Domain (Retail ERP + POS)

Retailers need a **unified commerce backbone**: planning, store operations, inventory, supply chain, forecasting, vendor and customer lifecycle, finance, compliance-oriented reporting, and **POS** with **online/offline** resilience. Multi-location and multi-country expansion implies **hierarchies** (company → region → store → POS terminal), **role-based access**, and **regional tax** (e.g., VAT/GST) configuration.

## 3. Architectural Style

Recommended pattern: **modular monolith** for the core API (Laravel) with **clear bounded contexts** (Inventory, Purchase, Sales, POS, Loyalty, HR, Finance, Archiving), plus **React 19** SPA for HQ/admin and optional **React** or native shell for POS UI depending on packaging strategy. Long-running analytics may later extract to read replicas or a warehouse; the theory document assumes **MySQL** as system of record.

```mermaid
C4Context
title SuperRetail — System context (theory)
Person(hq, "HQ User", "Planner, buyer, accountant")
Person(store_mgr, "Store Manager", "Operations")
Person(cashier, "Cashier", "POS")
System(superretail, "SuperRetail Cloud", "Multi-tenant SaaS API + Admin UI")
System_Ext(payment, "Payment Gateways", "Cards, wallets, local rails")
System_Ext(tax, "Tax / E-Invoicing", "Optional regional services")
Rel(hq, superretail, "HTTPS")
Rel(store_mgr, superretail, "HTTPS")
Rel(cashier, superretail, "HTTPS / local queue when offline")
Rel(superretail, payment, "Authorize / capture")
Rel(superretail, tax, "Validate / report")
```

## 4. Multi-Tenancy Theory

### 4.1 Tenant

A **tenant** is typically one **legal retailer entity** (holding company) or a **contractual billing unit**. All master data, transactions, users, and configuration are **scoped by `tenant_id`**.

### 4.2 Isolation Goals

- **Data isolation:** no cross-tenant reads/writes in application queries.
- **Operational isolation:** per-tenant rate limits, feature flags, backups, and retention.
- **Brand isolation:** custom domains, logos, email templates (optional enterprise tier).

### 4.3 Isolation Strategies (Conceptual)

| Strategy | Fit for SuperRetail | Notes |
|----------|---------------------|-------|
| Shared DB, shared schema + `tenant_id` | Default SaaS | Cost-effective; strict query discipline |
| Shared DB, schema per tenant | Mid-market | Stronger boundary; more ops overhead |
| Database per tenant | Enterprise / regulated | Highest isolation; highest cost |

This blueprint assumes **shared database, shared schema, mandatory `tenant_id`** unless a tenant is migrated to a dedicated tier.

## 5. High-Level Component View

```mermaid
flowchart TB
  subgraph Clients["Clients"]
    A[React 19 Admin SPA]
    B[POS Client — online/offline]
  end
  subgraph Edge["Edge"]
    WAF[WAF / CDN]
    LB[Load Balancer]
  end
  subgraph App["Application Tier — Laravel 13"]
    API[HTTP API + Auth]
    Jobs[Queues — sync, imports, statements]
    Sched[Scheduler — renewals, reminders]
  end
  subgraph Data["Data Tier — MySQL"]
    CORE[(Core transactional DB)]
    REP[(Read replica — optional)]
  end
  subgraph Files["Object Storage"]
    OBJ[Documents / images / exports]
  end
  A --> WAF --> LB --> API
  B --> WAF
  API --> CORE
  API --> OBJ
  Jobs --> CORE
  Sched --> CORE
  API -.-> REP
```

## 6. Identity, Authorization, Auditing

- **Authentication:** centralized IdP pattern (sessions + API tokens for POS).
- **Authorization:** RBAC with **tenant scope**; optional **ABAC** for store-level restrictions (e.g., cashier cannot see cost).
- **Audit:** append-only **audit log** for financial and master-data changes; POS **shift** and **till** events.

## 7. POS Online / Offline Theory

Offline POS relies on a **local durable queue** of sales events and **idempotent** server APIs. Conflict handling uses **server-authoritative** inventory and pricing with **versioned** price lists; when back online, the client **replays** queued transactions with **client-generated IDs** to avoid duplicates.

```mermaid
sequenceDiagram
  participant POS as POS Client
  participant Q as Local Queue
  participant API as SuperRetail API
  POS->>Q: Enqueue sale (offline)
  Note over POS,Q: Till continues with local pricing snapshot
  POS->>API: Connectivity restored
  loop Replay with idempotency keys
    POS->>API: POST sale (Idempotency-Key)
    API-->>POS: 200 OK or 409 conflict policy
  end
```

## 8. Finance & Compliance (Conceptual)

- **Chart of accounts** is tenant-configurable with **multi-currency** support at document level where required.
- **Subsidiary / branch** dimensions map to store hierarchy for reporting.
- **Tax engines** are configuration-driven (VAT/GST), not hard-coded per country in core tables.

## 9. Non-Functional Qualities

| Quality | Direction |
|---------|-----------|
| Availability | HA DB, stateless app servers, graceful POS degradation |
| Performance | Indexing by `tenant_id` + hot keys; pagination; async reports |
| Security | TLS, OWASP ASVS-aligned hardening, secrets vault |
| Observability | Structured logs with tenant trace IDs, metrics, alerting |
| Portability | MySQL as single RDBMS; avoid vendor-specific SQL in domain layer |

## 10. Technology Alignment (Declared Stack)

| Layer | Choice |
|-------|--------|
| API / domain services | **Laravel 13** |
| Admin / HQ UI | **React 19** |
| Primary database | **MySQL** (InnoDB, utf8mb4) |

This document is **theoretical** and contains **no application code**.
