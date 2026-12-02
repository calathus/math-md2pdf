# math-md2pdf

A portable converter for mathematical Markdown. Turn research notes into PDF or standalone LaTeX using Pandoc and XeLaTeX, with an optional repair filter for over-escaped mathematical expressions exported by AI chat tools.

**Version 0.1.0** · CLI + trusted-LAN web interface · Python standard library only (external Pandoc and TeX Live required).

## What it does

- Supports dollar, single-backslash and double-backslash math delimiters.
- Repairs the known export artifacts `\sum\_`, `f\(x)`, `\<` and `f\*g` inside parsed math nodes only.
- Converts Markdown to PDF or standalone LaTeX; keeps the input unchanged and only replaces a CLI output after success.
- Offers a local web page for file selection, pasted text, formatting options, PDF/TeX downloads and compiler error messages.
- Runs on Linux/WSL2; includes proposed Windows, systemd and Docker deployment methods.

**Important:** the repair filter is a heuristic, not a general LaTeX parser. It can change valid math escapes (for example literal `\_`, spacing `\>`, and discretionary `\*`). Use `--strict-math` for properly authored Markdown, and inspect all repaired equations. It cannot fix malformed math that Pandoc does not parse as a Math node.

## Quick start — Ubuntu, Debian, Kubuntu or WSL2

Install prerequisites (Python 3.10+):

```bash
sudo apt update
sudo apt install python3 python3-venv pandoc texlive-xetex \
    texlive-latex-extra texlive-fonts-recommended texlive-science
```

From the extracted project directory (or a Git clone):

```bash
bash deploy/install.sh
export PATH="$HOME/.local/bin:$PATH"
md2pdf --version
md2pdf examples/math-test.md
```

To persist the PATH, add `export PATH="$HOME/.local/bin:$PATH"` to `~/.bashrc` if it is not already present. The installer backs up conflicting commands in `~/.local/bin`; it does not remove a previous system-wide `md2pdf` or legacy Lua filter. Use `type -a md2pdf` to check which command runs.

Alternatively, use a project-local virtual environment:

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

For native Windows, install Python 3.10+, Pandoc, and MiKTeX or TeX Live (including XeLaTeX). Confirm `python`, `pandoc` and `xelatex` are on PATH, then run `powershell -File deploy/install.ps1` from the project directory. Add the printed Scripts directory to your user PATH. MiKTeX may need to install missing packages; the native Windows service has not been tested and WSL2 is preferred for serving requests. Some timeout behavior differs on Windows because only the direct child process is killed there.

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

Open <http://127.0.0.1:8080/>. Choose an `.md` file or paste Markdown, adjust settings and download a PDF or TeX file. The server does not keep a document history. For the web interface, images and raw content are disabled and YAML metadata is discarded; write a title as a Markdown heading instead. Use the trusted local CLI for advanced documents with images, templates and YAML headers.

### LAN / Proxmox LXC

Install the application in a general-purpose Ubuntu/Debian LXC with sufficient disk space and no sensitive data. No Docker is required. After installing the system dependencies, run:

```bash
sudo bash deploy/install-service.sh
sudo systemctl status md2pdf
```

The service starts on loopback only. For LAN access edit `/etc/default/math-md2pdf` to set `MD2PDF_HOST` to the container's LAN address (or `0.0.0.0` if you intend all interfaces), and `MD2PDF_PORT=8080` or another free port. Then:

```bash
sudo systemctl restart md2pdf
journalctl -u md2pdf -f
```

Open `http://<container-LAN-IP>:8080/` from a trusted client. Set firewall rules allowing only your trusted LAN clients; do not port-forward, expose via a public tunnel, or put this service on an untrusted network. The systemd unit runs as a dedicated unprivileged account with resource limits and filesystem protections. See [deployment notes](docs/deployment.md) if your LXC restricts systemd sandbox settings.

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

The web interface allows at most 1 MiB per input, two concurrent conversions by default, a 120-second conversion timeout, and 32 MiB per returned output. It has no database, history or external frontend dependencies. Server logs can contain compiler diagnostics (including snippets of input). Japanese-specific font configuration, image uploads, arbitrary LaTeX compilation and batch web conversion are not implemented in this release.

## Development and verification

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install .
python -m unittest discover -s tests -v
```

Tests exercise the actual installed Pandoc/XeLaTeX, prior export errors, strict mode, source preservation, failed conversion behavior, web requests and limits. Dependency-specific tests skip if Pandoc or XeLaTeX is missing; install both to run the complete suite. See `TESTED.md` for observed results. GitHub Actions is configured to run the suite and upload the example PDF on Ubuntu; the workflow itself runs once pushed to GitHub.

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
git tag -a v0.1.0 -m "Initial release"
git push origin v0.1.0
```

Review the included MIT license and ownership notice before public release; change them if needed. No GitHub repository has been created or published by this package.

## License

MIT; see [LICENSE](LICENSE). Pandoc and TeX Live are external dependencies distributed under their own licenses.
