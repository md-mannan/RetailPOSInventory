# SuperRetail Enterprise — Flowcharts (Mermaid)

Use this file as the **canonical flowchart pack**. Render with any Mermaid-capable viewer.

---

## F1 — End-to-end retail document spine (conceptual)

```mermaid
flowchart LR
  subgraph Demand["Demand"]
    FC[Forecast]
    RP[Replenishment proposal]
  end
  subgraph Buy["Purchase"]
    RFQ[RFQ / quotes]
    PO[Purchase order]
    GRN[Goods receipt]
    PI[Purchase invoice]
  end
  subgraph Sell["Sales / POS"]
    SO[Sales order optional]
    DEL[Delivery / pickup]
    INV[Sales invoice]
    POS[POS ticket]
  end
  subgraph Money["Finance"]
    JE[Journal entries]
    TB[Trial balance / statements]
  end
  FC --> RP
  RP --> RFQ
  RFQ --> PO
  PO --> GRN
  GRN --> PI
  PI --> JE
  SO --> DEL
  DEL --> INV
  POS --> INV
  INV --> JE
  JE --> TB
```

---

## F2 — Purchase-to-pay (detailed)

```mermaid
flowchart TB
  A[Purchase requisition / demand signal] --> B{Approved?}
  B -->|No| A
  B -->|Yes| C[Create RFQ or use catalog price]
  C --> D[Vendor quotations]
  D --> E[Compare vendors]
  E --> F[Select vendor]
  F --> G[Issue PO]
  G --> H[ASN optional]
  H --> I[Receive goods — scan / GRN]
  I --> J[QC / putaway to bin]
  J --> K[3-way match: PO, GRN, invoice]
  K --> L{Match OK?}
  L -->|No| M[Discrepancy workflow]
  M --> I
  L -->|Yes| N[Post AP invoice + inventory value]
  N --> O[Schedule payment / check print]
```

---

## F3 — POS sale (online path)

```mermaid
flowchart TB
  S[Open shift / till] --> L[Scan or search items]
  L --> P[Apply promos / loyalty / tax]
  P --> T{Tender selection}
  T --> C{Gateway auth?}
  C -->|Declined| T
  C -->|Approved| F[Finalize ticket]
  F --> G[Print receipt / email]
  G --> H[Update inventory movement]
  H --> I[GL posting optional near-real-time or batch]
```

---

## F4 — POS offline queue and replay

```mermaid
flowchart TB
  O[POS detects offline] --> Q[Enqueue ticket with client UUID]
  Q --> R[Continue selling from local snapshot]
  R --> U{Back online?}
  U -->|No| R
  U -->|Yes| V[Replay queue in order]
  V --> W{Server accepts idempotency?}
  W -->|Yes 200| X[Mark local as synced]
  W -->|Conflict| Y[Cashier resolution UI per policy]
  Y --> V
```

---

## F5 — Inventory transfer (store ↔ DC)

```mermaid
flowchart LR
  TR[Transfer request] --> APV{Approval}
  APV -->|Rejected| TR
  APV -->|Approved| PCK[Pick / pack]
  PCK --> SHP[Ship / receive at destination]
  SHP --> CLS[Close transfer — stock buckets update]
```

---

## F6 — Month-end finance close (retail)

```mermaid
flowchart TB
  M1[Freeze optional subledgers] --> M2[Accrue GRNI / uninvoiced receipts]
  M2 --> M3[Depreciation / prepaids if used]
  M3 --> M4[Bank reconciliation sign-off]
  M4 --> M5[Intercompany eliminations if multi-entity]
  M5 --> M6[Generate TB and management packs]
  M6 --> M7[Close period — lock postings]
```

---

## F7 — HR payroll integration (conceptual)

```mermaid
flowchart TB
  AT[Attendance capture] --> LV[Apply leave rules]
  LV --> PR[Payroll run draft]
  PR --> RV[Manager review]
  RV --> JE[Post payroll journal + payments]
  JE --> LN[Employee loan repayments if any]
```

---

## F8 — Loyalty earn / burn at POS

```mermaid
flowchart TB
  E[Sale lines priced] --> F{Promotion stack evaluation}
  F --> G[Compute points earn]
  G --> H{Redeem points / vouchers?}
  H -->|Yes| I[Validate liability balance]
  H -->|No| J[Finalize earn ledger]
  I --> K{Valid?}
  K -->|No| L[Remove redemption]
  K -->|Yes| J
```

---

## F9 — Archiving and reminders

```mermaid
flowchart TB
  U[User uploads document] --> M[Metadata + tags + linked entity]
  M --> O[Object storage pointer]
  M --> R[Reminder rules]
  R --> S[Scheduler fires notification]
```

---

These diagrams are **theory / process** only and do not imply a specific UI layout.
