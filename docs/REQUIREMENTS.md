# Requirements — math-md2pdf

Status: initial documentation baseline; reconcile against current source in B001. These requirements are not a change request.

| ID | Requirement | Status |
|---|---|---|
| R01 | Convert mathematical Markdown into PDF. | Previously documented; verify |
| R02 | Support standalone LaTeX output. | Previously documented; verify |
| R03 | Preserve inline and display math, including documented dollar and backslash delimiter conventions. | Previously documented; verify exact syntax |
| R04 | Preserve documented normalization/repair behavior and strict-math mode. | Previously documented; verify |
| R05 | Offer CLI and trusted-LAN web interfaces sharing conversion logic. | Previously documented; verify |
| R06 | Keep runtime independent of RH research and other KnowledgeBarn applications. | Project boundary |
| R07 | Preserve existing CLI options, request/response contracts and error behavior. | Compatibility requirement; inventory during audit |
| R08 | Keep web processing bounded, isolate temporary files and restrict unsafe input features. | Security requirement; verify details |
| R09 | Do not require database or permanent user-document storage for conversion. | Previously documented; verify |
| R10 | Maintain repeatable regression tests with real conversion tools where available. | Verification requirement |

## Documented v0.1.1 baseline

Source: README.md, SECURITY.md, CHANGELOG.md, docs/api.md and docs/deployment.md. These are existing documented contracts to verify, not new features.

- Python 3.10+, no Python runtime dependencies; Pandoc 3.1.11.1 minimum; XeLaTeX required for PDF.
- PDF and standalone TeX output; input unchanged; CLI output replaced only on success.
- Math repair inside parsed math nodes only; strict mode disables the heuristic. Inspect repaired equations; malformed/unparsed math is not repaired.
- Web file selection, drag-and-drop, paste, formatting options, downloads and compiler errors. No document history. Web images and raw content disabled; YAML metadata discarded. Trusted CLI permits advanced Pandoc features.
- Web defaults: 1 MiB input, 32 MiB output, 120-second timeout, two concurrent conversions (one in systemd template). REST accepts raw UTF-8 Markdown and `X-Math-Md2pdf: 1` is not authentication.
- Trusted local/LAN use only. No public exposure, hostile-input processing, TLS or authentication readiness claims. SECURITY.md is authoritative for existing restrictions.

## HTTP compatibility and operational requirements

- `docs/api.md` (HTTP API v0.1) is the existing contract for GET `/`, GET `/api/health`, POST `/api/convert` and POST `/api/latex`. Preserve request encoding, required headers, input bounds, allowed formatting options and defaults, rejection of unknown/duplicate options, attachment and error response formats, documented status codes, and the diagnostics header. Consult the reference rather than maintaining a duplicate parameter table here.
- Server job count and timeout are server settings, not request options. No authentication, CORS or TLS is documented. A successful health check is not evidence of successful compilation.
- Preserve the existing deployment restrictions in `docs/deployment.md`, `INSTALL.md` and `SECURITY.md`: local/limited trusted LAN, loopback by default, restricted firewall before LAN binding, no public tunnel, and no weakening of container or systemd isolation to work around deployment failures. Operational changes require separate approval.
- The API prose specifies `Content-Type: text/markdown; charset=utf-8` while its curl example uses `text/markdown` without a charset parameter. Verify actual acceptance against source/tests and report any ambiguity; do not silently choose a new contract.

## Scope exclusions

No viewer, document hierarchy management, browser extension, AI integration, new authentication/TLS service, public exposure, or deployment automation changes are authorized in B001. Future integrations may invoke the converter through its documented interfaces, not by duplicating conversion logic.

## Open requirements

Verify actual supported Markdown dialect, image and metadata policy in CLI vs web, allowed LaTeX content, size/timeout limits, API endpoints and error contracts against the documented baseline. Identify platform support and unverified deployment paths. Record discrepancies and propose changes only after audit. Do not presume feature support from examples alone.
