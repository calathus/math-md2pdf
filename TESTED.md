# Verification record — v0.1.0

Observed locally on Linux using Python 3.13.5, Pandoc 3.1.11.1 and XeTeX 0.999996 (TeX Live 2025/dev/Debian).

- 16 unit/integration tests passed from source; all 16 passed again against a wheel installed in a fresh virtual environment, with no skips.
- Built the Python wheel with setuptools and installed it locally without network access.
- Installed CLI entry point reported version 0.1.0 and generated the example PDF successfully.
- The regression examples (including double-backslash delimiters, escaped subscripts, parentheses, brackets, less-than signs and asterisks) compiled to PDF without compiler warnings in the web path.
- Verified PDF signature and rendered the web regression PDF to an image; visually checked mathematical equations and literal code sample.
- HTTP integration tests exercised local live requests for web assets, health, PDF and TeX downloads, invalid options, missing header and size limits.
- Bash installers passed `bash -n`. The systemd unit was inspected with `systemd-analyze verify`, which reported the expected absent installed executable at `/opt/math-md2pdf/venv/bin/md2pdf-server` (the service was not installed here).

Not verified: native Windows installation, actual Proxmox/LXC and systemd deployment, Docker build/runtime, GitHub Actions on GitHub, interactive browser rendering, and arbitrary user Markdown. No claim of hostile-input security or production readiness is made.
