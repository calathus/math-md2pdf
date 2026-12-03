## math-md2pdf v0.1.1 — Verified Development Baseline

**Milestone:** baseline-b002  
**Verification date:** December 2, 2026

### Improvements

- Established a structured agent-driven development framework.
- Introduced AGENTS.md for project scope, agent authorization and human approval gates.
- Completed the B001 baseline audit.
- Completed B002 development environment initialization and verification.
- Added Linux and Windows development initialization scripts.
- Updated README.md and INSTALL.md with reproducible development setup procedures.
- Established private Pandoc installation without modifying the system-installed version.

### Verification results

| Component | Result |
|---|---|
| Application version | 0.1.1 |
| Pandoc | 3.14 |
| Linux development initialization | PASS |
| Regression tests | 19/19 PASS |
| PDF conversion | PASS |
| Standalone LaTeX conversion | PASS |
| Strict-math conversion | PASS |
| Windows script static review | Completed |
| Native Windows execution | NOT RUN |

### Compatibility

The conversion engine and HTTP API remain unchanged. Existing working installations do not require reinstallation or service restart solely for these development changes.

### Known limitations

- Native Windows initialization has not been tested.
- Production deployment was not reverified during B002.
- The web application remains intended for trusted local and restricted LAN users only.

This release establishes the verified development baseline for future KnowledgeBarn integration.

