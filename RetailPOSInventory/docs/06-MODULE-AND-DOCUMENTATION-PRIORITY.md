# SuperRetail Enterprise — Documentation Priority & Module Development Sequence

**Purpose:** Single checklist derived from the documentation pack in this folder. Use it to read docs in a sensible order and to agree **which product areas to build first**. This file contains **no application code** — only ordered lists and brief rationale tied to the existing blueprints.

**Implementation note:** Application source code is **out of scope** for this document. Implementation begins only when you give an explicit command to start coding.

**Sources consolidated:** `README.md`, `00-EXECUTIVE-BLUEPRINT.md`, `01-THEORY-AND-ARCHITECTURE.md`, `02-MULTI-TENANCY-BLUEPRINT.md`, `03-MODULE-BLUEPRINT.md`, `04-FLOWCHARTS.md`, `05-PROJECT-PLAN.md`, `PROMPT.md` (product scope text), `07-ENTERPRISE-SOURCE-TREE.md` (target folder standard for implementation), `ddl/mysql-schema.sql` (logical data layer reference — read for schema intent, not as executable deliverable in this document).

---

## Part A — Read documentation in this order (priority)

| Priority | Document | Why read it first / next |
|----------|----------|---------------------------|
| 1 | `README.md` | Index of the pack; confirms stack and “theory-only” scope. |
| 2 | `00-EXECUTIVE-BLUEPRINT.md` | One-page vision, capability map, delivery anchors, artifact index. |
| 3 | `05-PROJECT-PLAN.md` | Phases, workstreams, governance, risks, exit criteria — **primary sequence authority** for delivery. |
| 4 | `03-MODULE-BLUEPRINT.md` | Maps product modules to bounded contexts, cross-cutting concerns, and dependencies. |
| 5 | `02-MULTI-TENANCY-BLUEPRINT.md` | Tenant lifecycle, request resolution, hierarchy (company → store → register → shift), POS sync direction. |
| 6 | `01-THEORY-AND-ARCHITECTURE.md` | Architectural style, NFRs, identity/audit/POS offline theory at system level. |
| 7 | `04-FLOWCHARTS.md` | Canonical process flows (purchase, sales, POS, finance, HR) for acceptance demos and test design. |
| 8 | `PROMPT.md` | Original feature inventory and marketing scope — cross-check nothing material was dropped from module planning. |
| 9 | `ddl/mysql-schema.sql` | Logical MySQL shape aligned to modules; use after contexts are understood. |

**Re-read triggers:** After any architecture decision (tenancy strategy, offline POS, posting model), update or add ADRs as `05-PROJECT-PLAN.md` governance suggests, then re-open `02-` and `01-` for consistency.

---

## Part B — Work to schedule before “module coding” (still product/engineering work)

Ordered to match **Phase 0** in `05-PROJECT-PLAN.md`:

1. Requirements baseline and domain glossary  
2. Context map (bounded contexts) — aligns with `03-MODULE-BLUEPRINT.md`  
3. Non-functional targets (performance, RPO/RTO, isolation tier)  
4. Integration list (payments, tax, e-invoicing, devices)  
5. Data migration approach from any legacy system  
6. Threat model v0 and test strategy  
7. Acceptance paths and demo scripts aligned with `04-FLOWCHARTS.md`  

---

## Part C0 — Canonical module register (documentation parity)

Everything below is **named explicitly** across `README.md`, `00-EXECUTIVE-BLUEPRINT.md`, `03-MODULE-BLUEPRINT.md`, `05-PROJECT-PLAN.md` (workstreams), or `PROMPT.md`. Use this as the **complete module inventory**; Part C is the **recommended build order** for the same items (some merged into bundles where docs treat them as one context).

**Bounded contexts (`03-MODULE-BLUEPRINT.md` context map)**

| # | Module / context | Stated in |
|---|------------------|-----------|
| 1 | Inventory Management | `03`, `PROMPT`, `05` WS3 |
| 2 | Purchase Management | `03`, `PROMPT`, `05` WS4 |
| 3 | Sales Management | `03`, `PROMPT`, `05` WS5 |
| 4 | POS / Till | `03`, `PROMPT`, `05` WS6 |
| 5 | Loyalty & Promotion Management | `03`, `PROMPT`, `05` WS8 |
| 6 | Attendance & HR Management | `03`, `PROMPT`, `05` WS9 |
| 7 | Finance / GL (AR, AP, bank, statements, ageing) | `03`, `PROMPT`, `05` WS7 |
| 8 | Archiving System | `03`, `PROMPT`, `05` WS10 |

**Platform & operations workstreams (`05-PROJECT-PLAN.md`)**

| # | Workstream | Stated in |
|---|------------|-----------|
| P1 | Platform — tenancy, billing, IAM | `05` WS1 |
| P2 | Core masters — item, org, tax | `05` WS2 (overlaps merchandising + hierarchy docs) |
| P3 | Observability / SRE | `05` WS11 |

**Cross-cutting concerns (`03-MODULE-BLUEPRINT.md` §10)**

| # | Concern | Stated in |
|---|---------|-----------|
| X1 | Workflow / approvals (matrix per document type and amount) | `03` |
| X2 | Reporting (operational near-real-time; statutory scheduled packs) | `03` |
| X3 | Master data governance (e.g. versioning for price lists and COA where required) | `03` |

**Executive capability themes (`00-EXECUTIVE-BLUEPRINT.md` mindmap — mapped to product areas)**

| Theme | Typical home in this plan |
|-------|-----------------------------|
| Planning (assortment signals, replenishment proposals) | Analytics & replenishment / planning v1 (with inventory and purchase feeds) |
| Store Ops (shifts, tills, promotions at lane) | Organization & hierarchy + POS + Loyalty |
| Inventory | Inventory Management |
| Supply Chain | Purchase Management |
| Demand (historical baselines, forecast v1) | Analytics & forecasting |
| CRM (customers and loyalty) | Customer/CRM foundations with Sales and POS; Loyalty module |
| SRM (vendors and quotes) | Purchase Management |
| Finance | Finance Management |
| HR | Attendance & HR Management |
| Archive | Archiving System |

**Architecture clients (`00`, `01`) — not separate “business modules” but delivery tracks**

| Track | Notes |
|-------|--------|
| React 19 — HQ / Admin | Administrative SPA per stack declaration |
| POS client — online/offline | Windows-first store client; sync theory in `01`, `02` |

**Security & governance called out in `05` (programs, not single feature toggles)**

| Program | Notes |
|---------|--------|
| Security & privacy (DPIA, pen-test before GA, secrets rotation) | Runs alongside delivery |
| Release train & feature flags per tenant | `05` governance |

---

## Part C — Module and capability development sequence (priority order)

Below is the **recommended build order** for product modules and platform capabilities, reconciling:

- Phased delivery in `05-PROJECT-PLAN.md`  
- Workstream dependencies in the same document’s diagram  
- Delivery anchors in `00-EXECUTIVE-BLUEPRINT.md`  
- Cross-cutting list in `03-MODULE-BLUEPRINT.md` §10  

Each row is a **sequence step**. Items marked **ongoing** should start early and continue across releases.

| Seq | Module / capability bundle | What it includes (from docs, not exhaustive) | Depends on |
|-----|------------------------------|-----------------------------------------------|------------|
| 0 | **Cross-cutting: observability & SRE** *(ongoing)* | Instrumentation, logging, tracing, alerting, staging/prod hygiene, release train support (`05` WS11) | Platform skeleton |
| 0b | **Cross-cutting: security & compliance program** *(ongoing)* | DPIA pattern, pen-test scheduling, secrets rotation policy, tenant isolation checks per `05` | Phase 0 governance |
| 1 | **Platform — tenancy, IAM, SaaS billing, admin experience** | Tenant provisioning and lifecycle; tenant resolution on every request; authentication; tenant-scoped RBAC; platform-operator separation; **billing/subscription** per `05` WS1; React admin shell foundation; audit log foundation; CI/CD; staging environment; **feature flags per tenant** (`05`) | Phase 0 outcomes |
| 2 | **Organization & site hierarchy** | Regions/countries, stores, warehouses, POS registers as identities; hierarchy per `02` | Platform (seq 1) |
| 3 | **Core merchandising masters** | Item master, categories, variants/UOM, barcode catalog, images, pricing foundations, tax/VAT-GST configuration hooks; aligns `05` WS2 with `03` inventory blueprint | Organization (seq 2) |
| 3b | **Master data governance** *(starts with seq 3, matures ongoing)* | Versioning policy for price lists, COA, and other governed masters per `03` §10 | Merchandising (seq 3); finance COA (seq 5) |
| 4 | **Inventory management** | Multi-location stock, **transfers**, stock ledger, adjustments, stocktake sessions, lot/serial/expiry, valuation policy hooks, negative-stock policy, ageing/ABC; goods receipt path for purchase | Merchandising masters (seq 3) |
| 4b | **Workflow & approvals** *(seed then expand per document type)* | Approval matrix by document type and amount threshold (`03` §10); first concrete use on purchase and finance documents | Organization + roles (seq 2, 1); becomes essential by Purchase (seq 6) |
| 5 | **Finance — baseline posting & GL spine** *(minimal viable early)* | Chart of accounts, journals, sub-ledger hooks for inventory and later AR/AP; trial balance for stock movement feeds (`05` Phase 2 exit language) | Inventory (seq 4), organization (seq 2) |
| 6 | **Purchase management** | Vendor master (**SRM**), inquiries/RFQ, quotation comparison, PO, GRN, purchase invoice, landed cost v1, returns/damage, multi-currency | Inventory (seq 4); finance baseline (seq 5); approvals (seq 4b) |
| 7 | **Sales management** | Opportunities, quotations, sales orders, deliveries, invoices, credit notes/returns, partial fulfillment; **customer master / CRM** hooks shared with POS and AR | Merchandising + inventory (seq 3–4); finance baseline (seq 5); approvals (seq 4b) |
| 8 | **POS (store till)** | Shifts, X/Z, held tickets, multi-tender, cashier/shift model, tax at lane, **payment gateway adapters**, online/offline queue and idempotent sync (`01`, `03`); **HQ React vs POS client** as two delivery surfaces (`00`) | Inventory + pricing/tax (seq 3–4); sales/AR links (seq 7); finance posting (seq 5+) |
| 9 | **Finance — AR/AP hardening & operations** | Statements, ageing, payment runs, bank reconciliation, cheque printing if in scope, parallel-run readiness (`05` Phase 6) | Purchase, sales, POS (seq 6–8) |
| 10 | **Loyalty & promotion management** | Rules engine v1, points ledger, vouchers as liability, BXGY/mix-match at POS (`03`, `05`) | POS (seq 8); finance control accounts (seq 5, 9) |
| 11 | **Attendance & HR management** | Attendance, leave, roster optional v1, device stub, payroll export, employee loans financially reflected (`03`, `05`) | Finance (seq 5, 9) |
| 12 | **Archiving / document management** | Metadata, object storage pointers, reminders, polymorphic attachments (`03`, `PROMPT`) | Stable entity keys (from seq 3 onward; matures in parallel) |
| 13 | **Reporting & analytics** *(layer grows over time)* | **Operational reporting** near-real-time; **statutory/report packs** scheduled (`03` §10); curated warehouse or materialized views (`05` Phase 9) | Transactions from seq 4–8 minimum |
| 14 | **Retail planning, replenishment & forecasting v1** | Assortment signals, replenishment proposals, demand forecast baseline, dashboards (`00` mindmap, `05` Phase 9, `04` demand spine) | Inventory, purchase, sales/POS history (seq 4–8); reporting layer (seq 13) |
| 15 | **Integration & external services hub** *(ongoing from first external call)* | Payment gateways, tax/e-invoicing adapters, webhooks (`01`, `PROMPT` integration themes); rate limits per tenant (`01`) | Platform (seq 1); relevant module per adapter |
| 16 | **Enterprise hardening tier** | Dedicated DB tier playbook, DR drills, API SLO path, pen-test remediation, advanced isolation (`05` Phase 10) | Prior modules per tenant tier |

**Parallelism note (planning only):** After sequence step 4, **Purchase (6)** and **Sales (7)** often proceed in parallel squads. **Archiving (12)**, **Reporting (13)**, **Integrations (15)**, and **Governance (3b, 4b)** trail features as those features appear. **Observability (0)**, **Security program (0b)**, and **Integrations (15)** never truly “finish.”

---

## Part D — Product themes from `PROMPT.md` mapped to the sequence above

| Theme in source prompt | Primary sequence step |
|------------------------|------------------------|
| Retail planning, demand, forecasting | 14 (with 13) |
| Store operations | 2, 8 |
| Inventory (categories, warehouses, serials, FIFO/LIFO/WAC, PDA stock check, assembling/disassembling, shelf labels, price checker, etc.) | 3, 4 |
| Supply chain / vendor / purchase | 6 |
| Vendor management / SRM | 6 |
| Customer management / CRM | 7, 8, 10 |
| POS (offline, shifts, tenders, tax, gateways) | 8, 15 |
| Loyalty & promotions | 10 |
| HR & attendance & payroll bridge | 11 |
| Finance (GL, AR/AP, bank rec, ageing, loans) | 5, 9, 11 |
| Archiving | 12 |
| Approvals / workflow trees | 4b |
| Operational vs statutory reporting | 13 |
| Master versioning (prices, COA) | 3b |
| “Database integration / real-time reports” | 0, 13, 15 |
| Multi-entity / multi-location / multi-country | 1, 2, 3 |

---

## Part E — How to use this file when you prompt next steps

State which **sequence step** (Part C) or **register row** (Part C0) you want to implement or refine, and whether you are in **Part B** (discovery) or **delivery**. This file does not replace `05-PROJECT-PLAN.md` exit criteria — use both together for phase gates and demos.

---

*Aligned with the SuperRetail Enterprise documentation pack. No application source code.*
