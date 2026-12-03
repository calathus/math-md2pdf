# Development plan

The project already exists. Establish evidence before altering it. Each stage requires a separate user authorization; completion of a stage does not authorize the next.

| Stage | Deliverable | Approval gate |
|---|---|---|
| B001 — Baseline Audit | Inventory, architecture, regression results, gaps, and [audit report](reports/B001-baseline-audit.md) | Complete and accepted by the user |
| B002 — Development Environment Initialization and Verification | Review setup scripts, document Linux/WSL2 and Windows setup, verify the existing Linux `.venv` with 19 regressions and PDF, LaTeX, and strict-math checks, and record results in the [B002 report](reports/B002-environment-verification.md) | Complete. Human review pending. Windows script review was static. |
| Baseline reconciliation (candidate) | Agreed requirements, architecture and decision records based on the audit | Separate authorization and agreed priorities |
| D001 — stabilization (if necessary) | Individually specified fixes with regression tests | Approve each bounded change |
| D002 — interface consolidation (if needed) | Documented CLI/web contracts and compatibility tests | Approve concrete interface requirements |
| D003 — integration readiness (future) | Approved integration contract for separate KnowledgeBarn components | Review security and integration design |
| D004 — operational changes (future) | Explicitly approved deployment/security verification plan | Separate production authorization |

B002 is the most recent authorized task. The project is at its human review gate. Baseline reconciliation and the D-series stages remain candidates and require separate user authorization.

For each subsequent task: establish revision and scope, record acceptance criteria, implement, verify, write a report, and stop for review.
