# Architecture and project decisions

Record rationale and authority, not merely the chosen technology. Status values: established scope, previously documented (verify), proposed, approved, superseded.

| ID | Decision | Status | Rationale / evidence to obtain |
|---|---|---|---|
| ADR-001 | Independent converter application | Established scope | Separate from RH research, MDViewer and future services |
| ADR-002 | Shared Python conversion logic for CLI and web | Previously documented (verify) | Avoid duplicate conversion implementations; inspect source |
| ADR-003 | Pandoc + XeLaTeX; normalization filter | Previously documented (verify) | Mathematical document support; verify packaged resources and versions |
| ADR-004 | Trusted local/LAN boundary; no public exposure | Existing documented policy | SECURITY.md explicitly rules out public exposure and untrusted input; no authentication/TLS or secure sandbox |
| ADR-005 | No new database or permanent conversion storage | Previously documented (verify) | Inspect output and temporary file lifecycle |
| ADR-006 | Baseline audit before implementation | Established scope | Protect the existing application; no unauthorized changes |
| ADR-007 | Separate staged specifications and agent authorization | Proposed workflow in this pack | Review each stage before opening next |

| ADR-008 | Preserve existing API and operational references as authoritative documented contracts | Proposed documentation rule | `docs/api.md`, `docs/deployment.md`, `INSTALL.md` and `SECURITY.md`; discrepancies to be reviewed, not silently corrected |

## New decision template

- ID / date / status / authorizing user instruction:
- Context and constraints:
- Alternatives considered:
- Decision and rationale:
- Consequences and compatibility/security impact:
- Evidence and affected files:
- Review or supersession conditions:

Do not mark a proposal approved without explicit authorization. During B001, report suggested corrections in the audit rather than rewriting decision history.
