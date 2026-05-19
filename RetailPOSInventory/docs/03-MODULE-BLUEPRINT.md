# Module Blueprint — Product Map to Bounded Contexts

This document maps your **Product Modules & Features** to **bounded contexts** suitable for a Laravel 13 API and React 19 admin experience, under **MySQL** and **multi-tenant SaaS**.

## 1. Context Map (Conceptual)

```mermaid
flowchart LR
  INV[Inventory]
  PUR[Purchase]
  SAL[Sales]
  POS[POS / Till]
  LOY[Loyalty & Promo]
  HR[HR & Attendance]
  FIN[Finance / GL]
  ARC[Archiving]
  INV <--> PUR
  INV <--> SAL
  INV <--> POS
  SAL <--> POS
  LOY <--> POS
  PUR <--> FIN
  SAL <--> FIN
  HR <--> FIN
  ARC -. documents .-> INV
  ARC -. documents .-> PUR
  ARC -. documents .-> SAL
  ARC -. documents .-> FIN
```

## 2. Inventory Management — Blueprint

**Purpose:** Authoritative item master, stock levels, valuation method configuration, serial/batch/expiry, ABC and ageing analytics.

| Your feature line | Design note |
|-------------------|-------------|
| Multi warehouse & shops | Stock is stored **per location** (warehouse vs store backroom) |
| Serialized / batch / expiry | Lot tables + movement traceability |
| FIFO / LIFO / WAC | **Valuation policy** per item category or company default |
| Negative stock | Policy flag per store; warnings vs hard block at POS |
| PDA stock check | Mobile client posts **count sessions** reconciled to adjustments |

```mermaid
flowchart TB
  IM[Item master] --> IV[Variants / UOM]
  IM --> BC[Barcode catalog]
  IM --> LP[Lot / serial profile]
  subgraph Movements
    GR[Goods receipt]
    TR[Transfers]
    ADJ[Adjustments]
    SLS[POS sale issue]
  end
  LP --> Movements
  Movements --> VAL[Valuation snapshots / COGS feed]
```

## 3. Purchase Management — Blueprint

**Purpose:** Source-to-pay for retail: inquiry → RFQ comparison → PO → GRN → AP invoice → landed cost allocation.

| Your feature line | Design note |
|-------------------|-------------|
| Landed cost | Cost layers allocated to receipt lines |
| Multi-currency | FX rate table per document date |
| Returns / damage | Debit note / return shipment workflow |

## 4. Sales Management — Blueprint

**Purpose:** B2B-style sales cycle (opportunity → quotation → SO → delivery → invoice) distinct from **POS retail** but sharing **item master** and **AR** hooks.

## 5. POS System — Blueprint

**Purpose:** High-throughput, cashier-centric sales with **shifts**, **X/Z reports**, **held bills**, **multi-tender**, promotions, and tax.

| Your feature line | Design note |
|-------------------|-------------|
| Online/offline | Local queue + **pricing snapshot** + idempotent sync |
| Multiple POS | Each register has identity; sales attributed to shift |
| Payment gateways | Adapter pattern per provider |

## 6. Loyalty & Promotion — Blueprint

**Purpose:** Promotional rules engine (mix & match, BXGY), loyalty points ledger, gift vouchers as **liability** in finance until redemption.

## 7. Attendance & HR — Blueprint

**Purpose:** Time capture, leave policies, payroll accrual exports, employee loans as **receivable** sub-ledger or GL control account.

## 8. Finance Management — Blueprint

**Purpose:** GL, AR/AP sub-ledgers, bank reconciliation, statements, ageing, payment runs.

```mermaid
flowchart LR
  JE[Journal entries] --> TB[Trial balance]
  TB --> FS[Financial statements]
  AR[AR sub-ledger] --> JE
  AP[AP sub-ledger] --> JE
  BK[Bank statements] --> REC[Reconciliation]
  REC --> JE
```

## 9. Archiving System — Blueprint

**Purpose:** Document metadata store + object storage pointer + reminders; links to any module entity via polymorphic **attachment registry**.

## 10. Cross-Cutting Concerns

- **Workflow / approvals:** generic approval matrix per document type and amount threshold.
- **Reporting:** operational reports near-real-time; statutory packs scheduled.
- **Master data governance:** versioning for price lists and COA changes where required.

---

No application code in this document; structural DDL is provided separately.
