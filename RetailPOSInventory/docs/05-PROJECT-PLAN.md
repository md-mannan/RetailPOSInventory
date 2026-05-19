# SuperRetail Enterprise — Premium Project Plan

**Stack (declared):** MySQL · Laravel 13 · React 19 · Multi-tenant SaaS · Windows-friendly POS with offline sync theory.

**Document type:** delivery plan and governance model — **no application code**.

---

## 1. Vision & Success Criteria

| Horizon | Success looks like |
|---------|-------------------|
| 90 days | Tenant onboarding, core masters, single-store POS happy path, basic GL |
| 180 days | Multi-store, purchase cycle, AR/AP, promotions, attendance |
| 12 months | Forecasting v1, advanced analytics, regional tax packs, enterprise isolation tier |

---

## 2. Governance

- **Steering committee:** monthly — scope, risk, capex/opex for infra.
- **Architecture board:** ADRs for tenancy, offline POS, finance posting model.
- **Security & privacy:** DPIA template, pen-test before GA, secrets rotation policy.
- **Release train:** two-week cadence with feature flags per tenant.

---

## 3. Workstreams

```mermaid
flowchart TB
  WS1[Platform — tenancy, billing, IAM]
  WS2[Core masters — item, org, tax]
  WS3[Inventory — stock, lots, valuation]
  WS4[Purchase — P2P]
  WS5[Sales — SO to invoice]
  WS6[POS — shifts, tenders, offline]
  WS7[Finance — GL, AR, AP, bank]
  WS8[Loyalty / promo engine]
  WS9[HR / attendance / payroll bridge]
  WS10[Archiving / DMS]
  WS11[Observability / SRE]
  WS1 --> WS2
  WS2 --> WS3
  WS3 --> WS4
  WS3 --> WS6
  WS5 --> WS6
  WS6 --> WS7
  WS4 --> WS7
  WS8 --> WS6
  WS9 --> WS7
  WS10 -.-> WS2
```

---

## 4. Phased Delivery (Premium Detail)

### Phase 0 — Discovery & blueprint freeze (3–4 weeks)

**Outcomes:** signed requirements baseline, non-functional targets, integration list (payments, tax), data migration approach.

**Artifacts:** domain glossary, context map, threat model v0, test strategy.

### Phase 1 — Platform skeleton (4–6 weeks)

**Outcomes:** tenant provisioning API, admin shell (React 19), auth/RBAC, audit foundation, CI/CD, staging environment.

**Exit criteria:** create tenant → invite user → role assignment → audit trail visible.

### Phase 2 — Merchandising & inventory core (6–8 weeks)

**Outcomes:** item master, categories, UOM, barcodes, warehouses/stores, stock ledger, adjustments, stocktake sessions.

**Exit criteria:** receive stock → sell on test POS path (may be API-only stub) → TB stock movement feed reconciles.

### Phase 3 — Purchase management (5–7 weeks)

**Outcomes:** vendor master, RFQ/quote comparison (configurable), PO, GRN, purchase invoice, landed cost allocation v1.

**Exit criteria:** 3-way match demo with discrepancy path.

### Phase 4 — Sales management (4–6 weeks)

**Outcomes:** opportunity/quotation/SO/delivery/invoice chain; credit notes/returns.

**Exit criteria:** SO partial fulfillment reflected in inventory and AR.

### Phase 5 — POS MVP (8–10 weeks)

**Outcomes:** shifts, X/Z, held tickets, multi-tender, tax/VAT-GST config, promo hooks, **offline queue design validation** with chaos testing.

**Exit criteria:** 20-register soak test; replay correctness 100% on idempotency suite.

### Phase 6 — Finance hardening (6–8 weeks)

**Outcomes:** COA templates, journals, TB, AP payment runs, bank rec, ageing.

**Exit criteria:** parallel run against sample legacy ledger within agreed variance.

### Phase 7 — Loyalty & promotions (4–6 weeks)

**Outcomes:** points ledger, vouchers as liability, BXGY and mix-match rules v1.

**Exit criteria:** financial impact of redemptions reconciles to GL control accounts.

### Phase 8 — HR & attendance (4–6 weeks)

**Outcomes:** shifts/rosters optional v1, attendance devices integration stub, leave, payroll export.

**Exit criteria:** signed-off payroll file to agreed format.

### Phase 9 — Analytics & forecasting v1 (6+ weeks)

**Outcomes:** curated warehouse schema or materialized views, demand forecast baseline models, retail dashboards.

**Exit criteria:** forecast vs actual backtesting KPI met.

### Phase 10 — Enterprise hardening (ongoing)

**Outcomes:** dedicated DB tier playbook, DR drills, 99.9% path for API SLO, pen-test remediation.

---

## 5. Risk Register (abridged)

| Risk | Mitigation |
|------|------------|
| Offline POS conflicts | Idempotency, price snapshots, explicit cashier resolution |
| Tenant data leaks | Composite keys, automated tests for tenant scope, periodic audits |
| Finance incorrect posting | Posting service with double-entry invariants, reconciliation dashboards |
| Scope creep on promotions | Rules engine versioning, kill switches per tenant |

---

## 6. Team Shape (reference)

- **Product:** 1 lead + 1 retail SME  
- **Engineering:** 2 backend, 2 frontend, 1 POS specialist, 1 SRE part-time  
- **QA:** 1 automation-focused  
- **Delivery PM:** 1  

Scale up during Phase 5–7.

---

## 7. Milestone Acceptance Pattern

Each phase closes with: **demo script**, **non-functional checklist**, **rollback plan**, **tenant feature flag** default-off until UAT sign-off.

---

This plan aligns documentation in `docs/` with a **premium**, audit-friendly enterprise rollout without prescribing implementation code.
