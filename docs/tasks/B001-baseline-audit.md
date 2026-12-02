# B001 — Audit the existing math-md2pdf baseline

Status: authorized initial task in AGENTS.md. Objective: establish the actual current implementation and protect working behavior before further development.

## Work packages

1. Record repository identity, revision, working-tree state, available documentation and relevant directory layout. Do not print secrets or unrelated files.
2. Inventory actual entry points, package modules, resources, conversion flow, supported math conventions, output types and CLI/web contracts. Reference source paths and line ranges. Produce an API traceability table for all documented routes, parameters/defaults, headers, responses, error behavior and corresponding source/test evidence; flag the Content-Type prose/example discrepancy without resolving it by changing the contract.
3. Inspect dependencies, version requirements, local configuration, deployment documentation, security and operational boundaries. Flag mismatches between README.md, SECURITY.md, TESTED.md, CHANGELOG.md, INSTALL.md, docs/api.md, docs/deployment.md and source. Include a static deployment traceability review of the installer/update/check scripts, unit/configuration, loopback/LAN restrictions, legacy port 18080, Docker settings and outstanding runtime checks. Report missing references including INSTALL.md if absent. Keep the original release documents unchanged and identify any proposed corrections in the report.
4. Inspect existing test scripts and run safe, applicable local verification defined in `docs/VERIFICATION.md`. Use existing dependencies and temporary files only. Report missing tools and skipped checks.
5. Produce an audit report, including actual architecture, capability matrix, verification results, documented-vs-observed discrepancies, known limitations, risk severity and recommended next tasks. Do not fix findings.
6. Update `docs/PROGRESS.md` with the result and final working-tree status. Stop for review.

## Authorized changes

Only create `docs/reports/B001-baseline-audit.md` and update `docs/PROGRESS.md`. Temporary test output may be written outside tracked source. No implementation, refactoring, upgrades, tests added to source, CI changes, commits or deployment actions. Preserve user changes. Report any accidental changes without reverting pre-existing work.

## Acceptance criteria

- A01 Repository, revision and initial/final status documented.
- A02 Actual interfaces and architecture mapped to source evidence, including the complete HTTP API traceability table.
- A03 Requirements R01–R10 classified as confirmed, partial, contradicted or unknown.
- A04 Verification V01–V12 classified with commands/evidence or reasons not run.
- A05 Security, deployment and documentation gaps identified, including static deployment traceability and unverified runtime checks, with no production access.
- A06 Report distinguishes facts, historical claims, inferences and recommendations.
- A07 No unauthorized modifications; progress updated; next task not started.

A blocked or failing test is a valid audit finding, not authorization to repair it. Use the report template and stop.
