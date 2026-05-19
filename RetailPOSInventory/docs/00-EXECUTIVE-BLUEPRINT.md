# SuperRetail Enterprise — Executive Blueprint (Single-Page)

**Product:** Multi-tenant SaaS **ERP for retail** with **HQ cloud** administration and **store POS** (Windows-first; online/offline synchronization in design).  
**Declared technology:** **MySQL 8+**, **Laravel 13** (API / domain services), **React 19** (administration and rich web clients).  
**Scale posture:** specialty retail, **5–500 stores**, multi-location and multi-country expansion paths.

---

## 1. One-Line Value Proposition

Unify **inventory, purchase, sales, POS, loyalty, HR, finance, and document archiving** under one **tenant-isolated** platform with **real-time** operational flow and **enterprise-grade** controls (roles, approvals, audit).

---

## 2. Capability Map (What the system *is*)

```mermaid
mindmap
  root((SuperRetail))
    Planning
      Assortment signals
      Replenishment proposals
    Store Ops
      Shifts and tills
      Promotions at lane
    Inventory
      Multi-location stock
      Serial batch expiry
      Valuation policies
    Supply Chain
      PO to GRN
      Landed cost
    Demand
      Historical baselines
      Forecast v1
    CRM
      Customers and loyalty
    SRM
      Vendors and quotes
    Finance
      GL AR AP
      Bank reconciliation
    HR
      Attendance leave
      Payroll bridge
    Archive
      Documents reminders
```

---

## 3. Logical Architecture Blueprint

```mermaid
flowchart TB
  subgraph Experience["Experience"]
    HQ[React 19 — HQ / Admin]
    POS[POS — online/offline client]
  end
  subgraph API["Laravel 13 — API platform"]
    REST[REST + future webhooks]
    AUTH[AuthN / RBAC tenant scoped]
    DOM[Domain modules]
  end
  subgraph Data["MySQL InnoDB"]
    TXN[(Transactional schema)]
  end
  subgraph Media["Blob store"]
    BLOB[Images receipts PDFs]
  end
  HQ --> REST
  POS --> REST
  REST --> AUTH
  AUTH --> DOM
  DOM --> TXN
  DOM --> BLOB
```

---

## 4. Tenancy & Trust Boundaries

- **Trust boundary:** each **tenant** is a data island inside shared infrastructure (default tier).  
- **User trust:** roles are **never** cross-tenant; platform operators use **separate** audited tools.  
- **POS trust:** device identity + register identity + shift state machine; **idempotent** ticket upload.

---

## 5. Data Authority (Golden Sources)

| Domain | System of record |
|--------|-------------------|
| Item / price list version | Tenant merchandising service |
| Stock quantity | `stock_ledger` derivations / on-hand snapshots policy |
| AR / AP balances | Finance sub-ledgers feeding GL batches |
| POS ticket | `pos_tickets` once finalized; immutable financial lines |

---

## 6. Delivery Anchors (read with `05-PROJECT-PLAN.md`)

1. **Platform first** — tenant, user, audit.  
2. **Inventory truth** — before scaling POS promotions.  
3. **POS MVP** — after item + tax + tender adapters stubbed.  
4. **Finance parallel run** — before decommissioning legacy GL.

---

## 7. Artifact Index (this repository documentation pack)

| Artifact | Location |
|----------|----------|
| Deep architecture theory | `docs/01-THEORY-AND-ARCHITECTURE.md` |
| Tenancy & sync blueprint | `docs/02-MULTI-TENANCY-BLUEPRINT.md` |
| Module-to-context blueprint | `docs/03-MODULE-BLUEPRINT.md` |
| Flowchart compendium | `docs/04-FLOWCHARTS.md` |
| Premium phased plan | `docs/05-PROJECT-PLAN.md` |
| Target source tree (dev standard) | `docs/07-ENTERPRISE-SOURCE-TREE.md` |
| MySQL DDL (logical) | `docs/ddl/mysql-schema.sql` |

---

**This file is intentionally non-code** (diagrams and tables only). SQL DDL is isolated under `docs/ddl/` as requested.
