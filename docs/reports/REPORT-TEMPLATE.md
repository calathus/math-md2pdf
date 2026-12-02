# [Task ID] — [Audit / implementation report]

Date: [date] | Status: [complete / partial / blocked]
Repository / branch / revision: [values]
Authorized task and specification: [paths / version]

## Summary
[Outcome, major findings and review gate.]

## Scope and environment
[Initial status, tool versions, dependencies, constraints.]

## Observed architecture and changes
[File/line evidence; for audit, describe current implementation and state no code changes.]

## Requirements traceability
| ID | Status | Evidence / discrepancy |
|---|---|---|
| [ID] | [confirmed / partial / contradicted / unknown] | [source/test] |

## Existing interface and deployment traceability (required for B001)
| Reference / contract item | Source or configuration | Test or inspection evidence | Status / discrepancy |
|---|---|---|---|
| [API route, option, response, operational restriction] | [path:line] | [method/result] | [confirmed / partial / contradicted / unknown] |

[Cover all API contract items in docs/api.md and deployment constraints in docs/deployment.md / INSTALL.md. Clearly label static versus runtime evidence and any missing documents.]

## Verification
| ID | Command or method | Expected | Observed / exit status | Result |
|---|---|---|---|---|
| [ID] | [command] | [criterion] | [evidence] | [PASS/FAIL/NOT RUN/NOT APPLICABLE] |

[Include test totals and explain skipped/blocked checks. Historical results separate.]

## Findings and risks
| ID | Severity | Evidence | Impact | Recommended action |
|---|---|---|---|---|
| F-01 | [level] | [source] | [impact] | [proposal, not implementation] |

## Decisions, deviations and limitations
[Disclose assumptions, choices made without explicit guidance, conflicts, unknowns and unverified environments.]

## Working-tree preservation
[Initial and final status, authorized changed files, any unexpected changes.]

## Next steps and review gate
[Recommended next task, no automatic authorization.]
