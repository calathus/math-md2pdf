# Changelog

## v0.1.1 — deployment and maintenance

- Drag-and-drop Markdown loading with filename preservation.
- Require Pandoc 3.1.11.1 or newer; report dependency errors at conversion and startup/health checks.
- Reuse `.venv` and private Pandoc; optional pinned amd64 download; systemd installation, update and live PDF smoke-test scripts.
- Preserve `Cache-Control: no-store` and test frontend assets and dependency checks.
- Document installation, migration, updating and recovery; CI matrix for two Pandoc versions; compatible Debian Docker base.
- See TESTED.md for actual verification and remaining target-environment checks.


## 0.1.0

- Shared Python conversion engine, CLI and trusted-LAN HTTP interface.
- PDF and standalone LaTeX output using Pandoc and XeLaTeX.
- Opt-out math compatibility filter based on the original WSL converter.
- User-level Linux/WSL and Windows installers; optional systemd and Docker deployment.
- Regression tests, example and GitHub Actions workflow.
