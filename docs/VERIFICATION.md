# Verification policy and baseline checks

Record the exact repository revision, working-tree state, Python/Pandoc/XeLaTeX versions, environment, commands, exit codes, test counts and limitations. Do not install missing dependencies in B001. Do not run unknown scripts before inspecting them. No production verification or external network access is authorized.

## Historical release evidence (not a new test run)

According to TESTED.md:

- v0.1.1: 19 tests passed from source (10.674 s) and a wheel in a fresh virtual environment (10.145 s), with no skips; Linux, Python 3.13.5, Pandoc 3.1.11.1, XeTeX TeX Live 2025/dev/Debian.
- Shell syntax checks and a Pandoc compatibility check passed. The optional download path was not executed. The systemd unit verification used substituted local paths; the service-check script used a mocked systemctl state. Neither proves an actual systemd installation or reboot.
- JavaScript syntax passed; Chromium policy prevented new interactive browser verification.
- LXC 100 previously: v0.1.0, Ubuntu 22.04.4, Python 3.10.12, private Pandoc 3.14, TeX Live 2022/dev, 16 tests passed (19.557 s); older Pandoc 2.9.2.1 failed. Operator confirmed drag-and-drop and manual systemd setup.
- Outstanding: v0.1.1 target 19 tests/service check, actual automated systemd install/update, startup/reboot/resource controls, CI matrix, native Windows, Docker. Do not execute target deployment checks during B001.

Local regression command documented by README.md: `python -m unittest discover -s tests -v` (use existing environment; do not install or upgrade packages). Check source before execution. A skipped test is not a pass. Do not modify TESTED.md during B001; report new evidence separately.

| Check | Expected evidence |
|---|---|
| V01 Repository identity | Git root, revision, branch, dirty state |
| V02 Dependency inventory | Local tool versions, packaging metadata, documented constraints |
| V03 Test inventory | Existing suites, CI commands, dependency requirements |
| V04 Existing regression suite | Actual local results or NOT RUN with reason |
| V05 PDF smoke test | Valid PDF produced from synthetic math Markdown using documented local CLI; temporary output |
| V06 LaTeX smoke test | Standalone LaTeX and math preserved using documented CLI |
| V07 Math compatibility | Existing tests or local synthetic checks for documented delimiters, normalization, strict mode |
| V08 Web interface and HTTP API | Compare all routes, options/defaults, validation, responses and errors with `docs/api.md`; inspect source/tests and use safe local loopback-only tests if available; no LAN binding |
| V09 Web security controls | Static source and existing tests for input limits, raw content, images, metadata, subprocess restrictions, cleanup |
| V10 Deployment docs | Compare `docs/deployment.md` and `INSTALL.md` with installer/update/check scripts, unit, defaults, Dockerfile and Compose; static review only, no live access or deployment execution |
| V11 Preservation | Compare initial/final Git status; no unauthorized tracked changes |
| V12 Reporting | Every result classified; gaps and unverified platforms stated |

### API and deployment coverage for V08–V10

- Map all four documented routes to implementation and tests. Distinguish `/api/health` dependency checking from an actual PDF smoke test. For conversion, cover successful PDF and LaTeX attachments, documented defaults and allowed options, unknown/duplicate options, missing/invalid headers, UTF-8 body and size bounds, no multipart/chunked requests, warning header and JSON error shape/statuses. Compare the complete parameter and error tables in `docs/api.md`. Check the Content-Type prose/example difference explicitly; do not change it in B001.
- Separate runtime evidence from static inspection for each case. Do not deliberately exhaust resources, trigger long upload timeouts or disable safeguards to provoke errors. Use existing safe tests/mocks for busy, timeout, compiler and I/O failures where available; otherwise record coverage gaps and NOT RUN runtime cases.
- Review loopback/LAN binding, port 18080 legacy update path, unit retention, account privileges, limits, backup/recovery, dependency selection and Docker isolation against `docs/deployment.md`, `INSTALL.md` and `SECURITY.md`. Record unverified install/update/startup/reboot and Docker behavior; never run installers, service checks against deployed services, or systemd changes during this audit. No weakening of isolation is authorized.

Use synthetic, non-sensitive input. Tests that start a local service must bind only to loopback, use an unused port and stop the agent-started process afterward; do not interact with an existing service. Avoid untrusted LaTeX payloads. Report missing capability instead of bypassing safeguards.

PASS means directly observed success; FAIL means attempted check did not meet its criterion; NOT RUN means not executed (reason required); NOT APPLICABLE requires justification. Historical results may be cited separately, never counted as new passes. Static inspection is not equivalent to a runtime test. Audit completion can include failures and blocked checks if faithfully documented.
