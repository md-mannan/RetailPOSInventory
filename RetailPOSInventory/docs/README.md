# SuperRetail Enterprise — Documentation Pack

This folder contains **theory-only** architecture, blueprint, flowcharts, MySQL DDL, and a phased project plan for **SuperRetail Enterprise**: a **multi-tenant SaaS** retail ERP with **store POS**, targeting **MySQL**, **Laravel 13**, and **React 19**.

| Document | Purpose |
|----------|---------|
| [00-EXECUTIVE-BLUEPRINT.md](00-EXECUTIVE-BLUEPRINT.md) | Executive scope, outcomes, and delivery framing |
| [01-THEORY-AND-ARCHITECTURE.md](01-THEORY-AND-ARCHITECTURE.md) | Concepts, tenancy model, security, deployment view |
| [02-MULTI-TENANCY-BLUEPRINT.md](02-MULTI-TENANCY-BLUEPRINT.md) | Tenant isolation, URLs, data boundaries, sync |
| [03-MODULE-BLUEPRINT.md](03-MODULE-BLUEPRINT.md) | Module map aligned to your feature list |
| [04-FLOWCHARTS.md](04-FLOWCHARTS.md) | Mermaid flowcharts (POS, purchase, finance, HR) |
| [05-PROJECT-PLAN.md](05-PROJECT-PLAN.md) | Premium phased delivery plan |
| [06-MODULE-AND-DOCUMENTATION-PRIORITY.md](06-MODULE-AND-DOCUMENTATION-PRIORITY.md) | Doc reading order + module build sequence |
| [07-ENTERPRISE-SOURCE-TREE.md](07-ENTERPRISE-SOURCE-TREE.md) | Target repo / `app` / frontend / tests tree (folders + file names; no code) |
| [PROMPT.md](PROMPT.md) | Original product brief (restore from backup if placeholder) |
| [ddl/mysql-schema.sql](ddl/mysql-schema.sql) | **MySQL DDL** — logical schema (no app code) |

**Note:** Diagrams use [Mermaid](https://mermaid.js.org/) (renders in GitHub, GitLab, VS Code, and many doc tools). No application source code is included, per scope.
