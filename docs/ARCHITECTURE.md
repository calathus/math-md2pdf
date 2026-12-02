# Architecture — preliminary baseline

Status: previously documented design; not yet confirmed against the checked-out repository.

```text
CLI (md2pdf)       Web interface / REST (md2pdf-server)
      |                         |
      +----- shared Python conversion engine -----+
                         |
             Pandoc + math normalization
                         |
             LaTeX source / XeLaTeX PDF
                         |
                  Output to caller
```

README.md and CHANGELOG.md document a shared Python conversion engine with a standard-library-only runtime, external Pandoc and XeLaTeX, packaged defaults, a math repair filter, and a web interface without a database, history or external frontend dependencies. Confirm the actual source paths, entry points, filter implementation, conversion command construction, resource loading and lifecycle. Do not assume an uninspected module layout.

## HTTP interface boundary

The existing API is documented in `docs/api.md` (v0.1). It separates UI delivery (`GET /`), dependency health (`GET /api/health`) and document conversion (`POST /api/convert`, `POST /api/latex`). Both conversion routes accept raw UTF-8 Markdown and return attachments or JSON errors. The health route does not compile a document. The browser uses the same API as other HTTP callers. Verify handler-to-engine mappings, validation, options/defaults, response handling and error branches; use the API document for the detailed contract. No external integration or API redesign is authorized.

## Security boundary

The existing design is for trusted local/LAN operation, not public service. SECURITY.md documents fresh temporary directories, metadata removal, rejection of parsed images/raw content, disabled raw input extensions, Pandoc sandbox mode, disabled TeX shell escape, `openin_any=p`, `openout_any=p` and timeouts. These measures do not guarantee confinement; the web API header is not authentication and the server has neither authentication nor TLS. README.md documents 1 MiB input, 32 MiB output, 120-second timeout and two concurrent conversions by default (one in the systemd template). Verify these controls without testing against production or exposing the service. Inspect command execution, file paths, cleanup, concurrency and LaTeX execution options; report potential weaknesses with file/line evidence and do not exploit them.

## Deployment baseline to verify from local documentation

README.md documents Python 3.10+, Pandoc >= 3.1.11.1 (3.14 as the LXC baseline), XeLaTeX, Linux/WSL2 and `.venv`. The standard systemd template defaults to loopback port 8080; the existing manual LXC 100 service is documented at port 18080. TESTED.md records a prior v0.1.0 LXC test and notes that v0.1.1 target checks are outstanding. These are documentary facts, not a live inventory. Check local files only; native Windows, Docker, automated systemd installation/update and reboot persistence remain unverified in the supplied record.

`docs/deployment.md` describes the installer and update scripts, dedicated service account, unit/configuration retention, HTTP/PDF checks, loopback default and trusted-LAN firewall prerequisite. It also documents a Debian trixie Docker image with non-root execution, read-only filesystem, temporary storage and resource limits, but not complete isolation or network denial. Review these against local scripts, the unit and Compose files without executing deployment actions. The reference recommends avoiding production proxy containers; the actual role of the historical LXC 100 host is not established by these supplied files. Report any placement conflict rather than altering infrastructure. `INSTALL.md` is referenced for detailed setup and recovery; it was not supplied when this patch was prepared and must be inspected in the actual repository.

## Future integration boundary

MDViewer, authentication, repository organization and AI adapters remain separate. A future action engine may call a documented CLI or service contract. No integration work is authorized by this architecture note.
