# math-md2pdf

A portable converter for mathematical Markdown. Turn research notes into PDF or standalone LaTeX using Pandoc and XeLaTeX, with an optional repair filter for over-escaped mathematical expressions exported by AI chat tools.

**Version 0.1.1** · CLI + trusted-LAN web interface · Python standard library only (external Pandoc and TeX Live required).

## What it does

- Supports dollar, single-backslash and double-backslash math delimiters.
- Repairs the known export artifacts `\sum\_`, `f\(x)`, `\<` and `f\*g` inside parsed math nodes only.
- Converts Markdown to PDF or standalone LaTeX; keeps the input unchanged and only replaces a CLI output after success.
- Offers a local web page for file selection, drag-and-drop, pasted text, formatting options, PDF/TeX downloads and compiler error messages.
- Runs on Linux/WSL2; supports automated systemd deployment and includes proposed native Windows and Docker deployment methods.

**Important:** the repair filter is a heuristic, not a general LaTeX parser. It can change valid math escapes (for example literal `\_`, spacing `\>`, and discretionary `\*`). Use `--strict-math` for properly authored Markdown, and inspect all repaired equations. It cannot fix malformed math that Pandoc does not parse as a Math node.

## Installation and maintenance

See [INSTALL.md](INSTALL.md) for supported tool versions, installation, the `pip install .` update workflow, Ubuntu 22.04 and LXC deployment, and frontend troubleshooting.

**After `git pull`, reinstall the application (`python -m pip install .`) and restart the server.** The normal installation copies Python code and frontend resources into the virtual environment.

## Quick start — Ubuntu, Debian, Kubuntu or WSL2

Install prerequisites (Python 3.10+). Pandoc 3.1.11.1 or newer is required; 3.14 is the tested LXC baseline; the Ubuntu 22.04 packaged version (2.9.2.1) is insufficient. See [INSTALL.md](INSTALL.md#3-ubuntu-2204-install-a-compatible-pandoc-privately) for the private binary setup before running the web application:

```bash
sudo apt update
sudo apt install git curl python3 python3-venv pandoc texlive-xetex \
    texlive-latex-extra texlive-fonts-recommended texlive-science
```

From the extracted project directory (or a Git clone):

```bash
bash deploy/install.sh --download-pandoc
export PATH="$HOME/.local/bin:$PATH"
md2pdf --version
md2pdf examples/math-test.md
```

The optional `--download-pandoc` flag installs Pandoc 3.14 privately on amd64 if the selected version is too old. Omit it if you have a compatible version. See INSTALL.md for checksum verification. To persist the PATH, add `export PATH="$HOME/.local/bin:$PATH"` to `~/.bashrc` if it is not already present. The installer backs up conflicting commands in `~/.local/bin`; it does not remove a previous system-wide `md2pdf` or legacy Lua filter. Use `type -a md2pdf` to check which command runs.

For a development checkout on Linux or WSL2, see [Development and verification](#development-and-verification). For manual project-local installation, use a virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install .
```

The installation uses pip's normal build isolation and may need access to the package index for setuptools. There are no Python runtime dependencies.

### Windows and WSL2

WSL2 is the recommended Windows setup. If your files are on `D:\mm\books\RH\mypapers`, open Ubuntu and run:

```bash
cd /mnt/d/mm/books/RH/mypapers
md2pdf RH-reading-order.md
explorer.exe .
```

Or from Windows PowerShell in that directory:

```powershell
wsl bash -lc '~/.local/bin/md2pdf RH-reading-order.md'
```

For native Windows, follow the [PowerShell development setup](INSTALL.md#22-native-windows-development) using Python 3.10+, Pandoc 3.1.11.1+, and MiKTeX or TeX Live with XeLaTeX. MiKTeX may need to install missing packages. Native Windows execution remains unverified. WSL2 is preferred for serving requests. Some timeout behavior differs on Windows because only the direct child process is killed there.

## CLI

```bash
md2pdf notes.md                          # notes.pdf
md2pdf notes.md report.pdf
md2pdf notes.md -o report.tex             # standalone LaTeX
md2pdf notes.md --format tex
md2pdf notes.md --paper a4 --font 12pt --margin 0.75in --toc
md2pdf notes.md --strict-math --number-sections
md2pdf --help
```

Defaults: US Letter, 11 pt, 1 inch margins, 120-second timeout. Formatting is selected by CLI flags or browser controls. The packaged `defaults.yaml` contains Pandoc reader and engine settings. Advanced local users can supply `--defaults path/to/custom.yaml`; the explicit command options take precedence for reader and engine, and Pandoc may combine duplicate variables, so avoid redefining paper, font and geometry there. Only use a trusted defaults file and trusted local Markdown. Relative CLI image paths resolve from the source directory.

## Local web application

```bash
md2pdf-server --host 127.0.0.1 --port 8080
```

Open <http://127.0.0.1:8080/>. Choose or drag and drop an `.md` file, or paste Markdown, adjust settings and download a PDF or TeX file. The server does not keep a document history. For the web interface, images and raw content are disabled and YAML metadata is discarded; write a title as a Markdown heading instead. Use the trusted local CLI for advanced documents with images, templates and YAML headers.

### Permanent LAN service (Linux / Proxmox LXC)

Install the OS prerequisites above, then clone the project into `/opt/math-md2pdf` as an administrator. Stop any foreground converter before installing.

```bash
cd /opt/math-md2pdf
sudo bash deploy/install-service.sh --download-pandoc
```

The installer reuses `.venv`, checks Pandoc, installs the package, runs tests and an unprivileged PDF conversion, installs and enables the systemd unit, and verifies live HTTP/PDF output. Defaults: loopback `127.0.0.1:8080`, one conversion job, half a CPU core and 2 GiB RAM. It preserves an existing `/etc/default/math-md2pdf` and backs up the existing unit.

**Existing manual LXC 100 deployment:** keep the working systemd unit and update the application (after recording the known-good Git commit and pulling once to obtain the new script):

```bash
sudo bash deploy/update-service.sh http://127.0.0.1:18080
```

For initial migration to the new unit template, only if `/etc/default/math-md2pdf` does not yet exist, explicitly preserve your LAN address and port:

```bash
sudo bash deploy/install-service.sh --host 0.0.0.0 --port 18080
```

Configure trusted-client firewall restrictions before LAN binding. For routine maintenance:

```bash
sudo systemctl status md2pdf --no-pager
sudo journalctl -u md2pdf -n 50 --no-pager
sudo bash deploy/update-service.sh http://127.0.0.1:18080
```

Use the actual service address; the URL may be omitted with the standard installer-generated configuration. See [INSTALL.md](INSTALL.md) for recovery and service management. Documentation-only changes require only `git pull`. The converter has no authentication or TLS; never expose it through a public tunnel or port forward. Prefer a dedicated low-trust LXC.

### Optional Docker

```bash
docker compose up -d --build
```

By default, Compose publishes to loopback only. For LAN use, change the host portion of the `ports` mapping to the appropriate LAN address and set firewall rules. The container is non-root, read-only except for temporary storage, and resource-limited. The provided Docker recipe is not yet build-tested.

## REST API

The request body is raw UTF-8 Markdown, **not multipart form data**. Send the required header `X-Math-Md2pdf: 1` (a browser cross-origin protection measure, not authentication).

```bash
curl --fail-with-body -X POST \
  -H 'Content-Type: text/markdown; charset=utf-8' \
  -H 'X-Math-Md2pdf: 1' \
  --data-binary @RH-reading-order.md \
  'http://127.0.0.1:8080/api/convert?paper=letter' \
  -o RH-reading-order.pdf
```

See [API documentation](docs/api.md) for all options. An error response is JSON and may be written to the output filename by curl; check its exit status before opening the output.

## Security and limitations

The web service is a small Python standard-library HTTP server intended only for **trusted local or LAN users**. It is not a production or public multi-user server. It has no user authentication or TLS. TeX is a programmable language, and shell escape restrictions, Pandoc sandbox mode, per-job directories and TeX file-access settings **do not constitute complete isolation**. Do not submit unknown or hostile documents. Never expose the service publicly; keep it away from sensitive files and credentials. See [SECURITY.md](SECURITY.md).

The web interface allows at most 1 MiB per input, two concurrent conversions by default (one in the systemd template), a 120-second conversion timeout, and 32 MiB per returned output. It has no database, history or external frontend dependencies. Server logs can contain compiler diagnostics (including snippets of input). Japanese-specific font configuration, image uploads, arbitrary LaTeX compilation and batch web conversion are not implemented in this release.

## Development and verification

On Linux or WSL2, install the documented Python and XeLaTeX prerequisites, then run the project-local initializer from the repository root as your normal user.

```bash
bash deploy/init-dev.sh --test
source .venv/bin/activate
md2pdf --version
```

The initializer creates or reuses `.venv` and installs the project using local build tools by default. Add `--download-pandoc` if you need the checksum-verified private Pandoc 3.14 on Linux x86_64 or aarch64. Add `--allow-pip-downloads` if build requirements are missing and you want pip to fetch them. Use `python -m unittest discover -s tests -v` after activation to rerun just the tests. Both setup paths, including the native Windows per-user installer, are documented in [INSTALL.md](INSTALL.md#21-project-local-development-on-linux-or-wsl2).

The 19 tests cover installed Pandoc and XeLaTeX conversion, math repair, strict mode, file preservation, and HTTP behavior on loopback. Use compatible conversion tools to run the full suite. The [B002 report](docs/reports/B002-environment-verification.md) records the local Linux run. [TESTED.md](TESTED.md) records release verification. GitHub Actions is configured to test Pandoc 3.1.11.1 and 3.14 on Ubuntu and upload example PDFs.

## Agent-assisted development and documentation

This converter is the independent `math-md2pdf` component of KnowledgeBarn. Keep it separate from MDViewer, repository management, authentication, browser extensions and AI orchestration. The existing CLI, trusted-LAN HTTP interface and conversion behavior are the baseline to preserve.

Open this Git repository as the agent's workspace. The root [AGENTS.md](AGENTS.md) defines its authority and restrictions. B001, the baseline audit, has been accepted. B002, Development Environment Initialization and Verification, is complete and awaiting human review.

| Document | Purpose |
|---|---|
| [AGENTS.md](AGENTS.md) | Agent scope, active task, working rules and handoff. Read first. |
| [REQUIREMENTS.md](docs/REQUIREMENTS.md) | Documented capabilities, compatibility requirements and exclusions. |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Documented architecture and boundaries to verify against source. |
| [DEVELOPMENT_PLAN.md](docs/DEVELOPMENT_PLAN.md) | Stages, deliverables and separate approval gates. |
| [DECISIONS.md](docs/DECISIONS.md) | Decisions, rationale and approval status. |
| [PROGRESS.md](docs/PROGRESS.md) | Active task, progress, blockers and next review gate. |
| [VERIFICATION.md](docs/VERIFICATION.md) | Test policy, historical evidence and baseline checks. |
| [B001-baseline-audit.md](docs/tasks/B001-baseline-audit.md) | First authorized task and acceptance criteria. |
| [B002-environment-verification.md](docs/reports/B002-environment-verification.md) | Initialization script review and local verification results. |
| [Specifications guide](docs/specifications/README.md) / [template](docs/specifications/SPEC-TEMPLATE.md) | Approved implementation specifications and their standard format. |
| [Reports guide](docs/reports/README.md) / [template](docs/reports/REPORT-TEMPLATE.md) | Audit and implementation report format and evidence rules. |
| [INSTALL.md](INSTALL.md) | Existing installation, maintenance and recovery procedures. |
| [docs/api.md](docs/api.md) | Existing HTTP API contract: routes, options, headers, responses and errors. |
| [docs/deployment.md](docs/deployment.md) | Existing LXC/systemd and Docker operational procedures and deployment limitations. |
| [SECURITY.md](SECURITY.md) | Existing trusted-use security policy and deployment restrictions. |
| [TESTED.md](TESTED.md) | Historical release verification, including checks not yet executed. |
| [CHANGELOG.md](CHANGELOG.md) | Existing release history. |

The original API, deployment, installation, security, verification and release-history documents remain the references for their respective subjects. The new agent documents summarize constraints and track development; they do not replace those references. Record any conflicting documentation or source behavior in the audit for review.

### Development workflow

1. Audit the current revision and review the results before making changes.
2. Define a bounded change and acceptance tests in a versioned specification.
3. Explicitly authorize that task and update the active scope in `AGENTS.md`.
4. Implement only the authorized work, run tests and write a report.
5. Review the evidence and authorize the next task separately.

Initial agent prompt: “Read AGENTS.md and the referenced documentation. Execute B001 without changing application code or deployment configuration. Write the audit report, update progress and stop for review.”

The documentation roadmap is not authorization to implement future stages. Historical results in TESTED.md are not newly executed tests. This documentation setup does not alter the release version or require application reinstallation or service restart.

## Publish your own GitHub repository

This archive contains source, not an initialized Git repository. Extract it, then from the project directory:

```bash
git init -b main
git add .
git commit -m "Initial math-md2pdf release"
```

On GitHub, create an empty repository named `math-md2pdf` (do not initialize it with a README or license). Replace `YOUR-USERNAME` with your own GitHub username:

```bash
git remote add origin https://github.com/YOUR-USERNAME/math-md2pdf.git
git push -u origin main
```

Authenticate with your normal GitHub workflow. After the tests pass on GitHub, optionally tag the release:

```bash
git tag -a v0.1.1 -m "Deployment and drag-and-drop update"
git push origin v0.1.1
```

Review the included MIT license and ownership notice before public release; change them if needed. No GitHub repository has been created or published by this package.

## License

MIT; see [LICENSE](LICENSE). Pandoc and TeX Live are external dependencies distributed under their own licenses.
