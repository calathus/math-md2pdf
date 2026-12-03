# Installation, updates and maintenance

This guide describes math-md2pdf v0.1.1. It distinguishes the source checkout from the installed Python package. Read [SECURITY.md](SECURITY.md) before enabling network access.

## 1. Requirements and compatibility

- Python 3.10 or later, with virtual environment support.
- Pandoc: require 3.1.11.1 or newer; 3.14 was verified on LXC 100 with v0.1.0. Use a maintained compatible version and run the regression suite. The web converter requires `--sandbox`; do not remove it to support older versions.
- XeLaTeX and the appropriate TeX Live or MiKTeX packages.
- Git for source updates. No database or additional Python runtime dependencies are required. Building the package can require Internet access to obtain setuptools.

Observed deployment results: Ubuntu 22.04.4 LTS, Python 3.10.12, Pandoc 3.14 and XeTeX (TeX Live 2022/dev/Debian): all 16 original regression tests passed in 19.557 seconds. Ubuntu 22.04's packaged Pandoc 2.9.2.1 did not pass the complete suite (four errors and one failure). Browser conversion and drag-and-drop were subsequently reported working by the operator. The operator subsequently reported completing the manual systemd setup on LXC 100. The service status, health response, reboot behavior and post-update regression results have not been independently recorded.

## 2. Linux or WSL2 installation

Run as a normal user, except for system package installation:

```bash
sudo apt update
sudo apt install git curl python3 python3-venv pandoc wget \
    texlive-xetex texlive-latex-extra \
    texlive-fonts-recommended texlive-science
mkdir -p ~/github
cd ~/github
git clone https://github.com/calathus/math-md2pdf.git
cd math-md2pdf
python3 -m venv .venv
source .venv/bin/activate
python -m pip install .
```

Check the external tools:

```bash
command -v pandoc
pandoc --version | head -n 1
pandoc --help | grep -- --sandbox
xelatex --version | head -n 1
```

If Pandoc is too old or lacks sandbox support, see section 3 before testing the web service. For a development checkout, use the corresponding procedure below.

### 2.1. Project-local development on Linux or WSL2

Install the Python 3.10+ virtual environment and XeLaTeX prerequisites above, then run from the repository root as your normal user. With a compatible Pandoc and the local Python build tools available, initialize the checkout and run the existing tests as follows.

```bash
bash deploy/init-dev.sh --test
source .venv/bin/activate
command -v pandoc
pandoc --version
md2pdf --version
```

[`deploy/init-dev.sh`](deploy/init-dev.sh) creates or reuses the checkout's `.venv` and installs the package there with pip. It checks Python, Pandoc, and XeLaTeX, and uses local build tools by default. It leaves system packages and service configuration alone. Rerun the initializer after package or bundled resource changes, or add `--test` whenever you want it to run the 19-test suite. From an initialized checkout, run tests alone with `python -m unittest discover -s tests -v` after activation. The web tests use a temporary loopback server.

- If Pandoc is missing or below 3.1.11.1, use `bash deploy/init-dev.sh --download-pandoc --test`. On Linux x86_64 and aarch64 the initializer selects the Pandoc 3.14 archive, checks its pinned SHA-256, and installs the executable at `.venv/bin/pandoc`. Activation puts that directory first on `PATH`.
- If pip reports missing local build requirements and network access is intended, add `--allow-pip-downloads` to the initializer command. This option lets pip obtain build requirements and can be combined with `--download-pandoc` and `--test`.
- `bash deploy/init-dev.sh --help` lists the options. See section 4 for conversion checks.

### 2.2. Native Windows development

Install Python 3.10+, Pandoc 3.1.11.1 or newer, and XeLaTeX from TeX Live or MiKTeX. Make `python`, `pandoc`, and `xelatex` available on `PATH`. From the repository root in PowerShell, run the existing per-user installer and use its environment to verify the installation.

```powershell
powershell -File .\deploy\install.ps1
$DevScripts = Join-Path $env:LOCALAPPDATA 'math-md2pdf\venv\Scripts'
& (Join-Path $DevScripts 'md2pdf.exe') --version
& (Join-Path $DevScripts 'python.exe') -m unittest discover -s tests -v
```

[`deploy/install.ps1`](deploy/install.ps1) checks for the three external commands and the minimum Pandoc version, creates the virtual environment under `%LOCALAPPDATA%\math-md2pdf\venv`, and installs the checkout with pip's normal build workflow. Pip may obtain build requirements from its configured index. Run the tests separately as shown. The explicit paths let you use the environment without changing your user `PATH`. Native Windows execution remains unverified in B002. For WSL2, follow the Linux procedure above.

## 3. Ubuntu 22.04: install a compatible Pandoc privately

This is the procedure used successfully on LXC 100. It leaves the system-managed `/usr/bin/pandoc` untouched. Run from the project checkout with `.venv` already created and writable by the installing administrator/user.

Check the architecture:

```bash
dpkg --print-architecture
```

For `amd64` only, obtain the official Pandoc 3.14 release archive. For other architectures, select the appropriate archive from the [official release](https://github.com/jgm/pandoc/releases/tag/3.14). Review the release and verify its published checksum or provenance if available before installing; no checksum is asserted by this guide.

```bash
# Run in the checkout, not /tmp.
venv_path="$PWD/.venv"
tmpdir=$(mktemp -d)
wget -O "$tmpdir/pandoc.tar.gz" \
  https://github.com/jgm/pandoc/releases/download/3.14/pandoc-3.14-linux-amd64.tar.gz
# After verifying the download, extract and install:
tar -xzf "$tmpdir/pandoc.tar.gz" -C "$tmpdir"
install -m 755 "$tmpdir/pandoc-3.14/bin/pandoc" "$venv_path/bin/pandoc"
source .venv/bin/activate
hash -r
command -v pandoc
pandoc --version | head -n 1
pandoc --help | grep -- --sandbox
```

The selected executable should be `.venv/bin/pandoc` and report `pandoc 3.14`. The temporary download directory can be removed after verification. This private executable will need to be restored if you delete or recreate `.venv`. Monitor upstream security updates rather than treating 3.14 as a permanent security pin.

## 4. Acceptance tests and local usage

```bash
source .venv/bin/activate
md2pdf --version
python -m unittest discover -s tests -v
md2pdf examples/math-test.md
ls -lh examples/math-test.pdf
```

Version 0.1.1 contains 19 tests. Require all tests to pass without dependency-related skips. Open the PDF and inspect the mathematics. Test a real exported Markdown file too. For example, under WSL2:

```bash
md2pdf /mnt/d/mm/books/RH/mypapers/RH-reading-order.md
```

This replaces an existing PDF with the same filename only after successful conversion. Supply an explicit alternate output path to preserve a prior PDF.

## 5. What pip actually installs

`git pull` updates the source checkout. It does not update the installed package.

`python -m pip install .` builds the project described in `pyproject.toml`, installs the application in the active virtual environment, registers the `md2pdf` and `md2pdf-server` commands, and copies package resources including HTML, JavaScript, CSS, Lua filters and YAML files. It is not merely a dependency installation command.

On the verified LXC installation:

| Component | Location |
|---|---|
| Git checkout | `/opt/math-md2pdf` |
| Virtual environment | `/opt/math-md2pdf/.venv` |
| Pandoc 3.14 | `/opt/math-md2pdf/.venv/bin/pandoc` |
| Installed resources | `.venv/lib/python3.10/site-packages/math_md2pdf/resources` |
| Source resources | `src/math_md2pdf/resources` |

The Python version determines the `lib/python3.10` portion. For another Python version, locate the installed package dynamically:

```bash
python -c 'import math_md2pdf; print(math_md2pdf.__file__)'
```

For development, `python -m pip install -e .` generally makes source edits available without rebuilding the package. A running server may still need restarting. Reinstall if package metadata or entry points change. Use normal, non-editable installation on the deployment server.

## 6. LXC deployment (existing manual installation)

Prefer a dedicated or low-trust general-purpose container over a production web proxy. LXC 100 was used for the trusted operator's test; sharing a production Nginx container increases the impact of converter vulnerabilities. Do not expose the application publicly or through a public tunnel. No changes to Nginx or Cloudflare are required.

In the LXC shell, as root, check `hostname`, `df -h /`, `free -h` and `nproc`. Install the system prerequisites from section 2 (omit `sudo` in a root shell). Clone into `/opt/math-md2pdf` only if the checkout does not already exist. Create `.venv`, install the package, install the private Pandoc if necessary, and run the tests as in sections 2–4.

Create the dedicated account if absent:

```bash
id md2pdf >/dev/null 2>&1 || \
    useradd --system --user-group --create-home \
      --shell /usr/sbin/nologin md2pdf
```

Keep the checkout and installed package administrator-owned and not writable by the service account. Verify access:

```bash
runuser -u md2pdf -- /opt/math-md2pdf/.venv/bin/pandoc --version
ss -ltnp | grep ':18080' || true
```

Start on loopback first, as root invoking the unprivileged account:

```bash
runuser -u md2pdf -- env \
    PATH=/opt/math-md2pdf/.venv/bin:/usr/bin:/bin \
    /opt/math-md2pdf/.venv/bin/md2pdf-server \
    --host 127.0.0.1 --port 18080 --jobs 1 --timeout 120
```

The foreground terminal stays occupied. In another LXC shell, test `curl --fail http://127.0.0.1:18080/api/health`. Stop with Ctrl+C. After configuring the LAN firewall to allow only trusted clients, restart with `--host` set to the LXC's actual LAN IPv4 address (use `hostname -I` to identify it). The previously tested setup used `0.0.0.0`, which listens on all IPv4 interfaces and requires appropriate firewall restrictions. Open `http://<LXC-LAN-IP>:18080/` in the browser. Upload or drag a Markdown file, convert it, and inspect the result. One conversion at a time is recommended on the tested single-core LXC.

## 7. Update an existing LXC installation

### Automated update (recommended)

Use a trusted, administrator-owned checkout. On the first upgrade from v0.1.0, record the known-good commit and pull to obtain the new script:

```bash
cd /opt/math-md2pdf
git rev-parse HEAD
git pull --ff-only origin main
bash deploy/update-service.sh http://127.0.0.1:18080
```

For a standard installation with `/etc/default/math-md2pdf`, `bash deploy/update-service.sh` is sufficient. The script refuses a dirty checkout or branch other than `main`, pulls fast-forward only, preserves the unit, configuration and private Pandoc, stops the service, rebuilds and reinstalls the package, runs tests, tests conversion as the service user, starts the service and verifies HTTP/PDF output. Failed builds or tests leave the service stopped. For recovery, note the previous commit printed by the script (or the known-good commit recorded before the first pull), review the failure, check out that known-good commit in detached mode, reinstall it with `.venv/bin/python -m pip install --force-reinstall --no-cache-dir --no-deps .`, rerun its tests with `.venv/bin` on PATH and start the existing service only after they pass. Return to `main` when ready to retry. If an HTTP smoke test fails, inspect `journalctl -u md2pdf -n 50 --no-pager`. Do not discard local changes or delete `.venv`.

### Manual update

After committing and pushing changes to GitHub, stop the foreground server with Ctrl+C (or stop the corresponding systemd unit if one has been configured). In the LXC, as the administrator:

```bash
cd /opt/math-md2pdf
git status --short
git pull --ff-only origin main
source .venv/bin/activate
python -m pip install --force-reinstall --no-cache-dir .
pandoc --version | head -n 1
python -m unittest discover -s tests -v
```

Review unexpected local changes before pulling; do not reset or overwrite them blindly. If any step fails, stop and diagnose it before proceeding. Do not restart the new version unless the tests pass. Restart using the same account, address, port and PATH as before. For a configured systemd service, use `systemctl start md2pdf` after stopping it and check the status, health endpoint and journal (section 9). Documentation-only changes need only a Git pull; there is no need to reinstall or restart the application.

The `pip install` step is mandatory for this non-editable deployment, even for a frontend-only change. It does not remove the separately installed Pandoc binary in `.venv/bin`.

## 8. Troubleshoot stale frontend files

First check the checkout and the installed package:

```bash
git log --oneline -3
python -c 'import math_md2pdf; print(math_md2pdf.__file__)'
installed=$(python -c 'from math_md2pdf.converter import RESOURCES; print(RESOURCES)')
for f in index.html style.css app.js; do
    cmp "src/math_md2pdf/resources/$f" "$installed/$f" || break
    echo "$f: IDENTICAL"
done
```

If the files differ after reinstalling, inspect the build directory. If it contains only disposable setuptools build output, remove that directory from the checkout and repeat the forced installation in section 7. Never delete `.venv` to fix a stale frontend without planning to restore its private Pandoc executable.

Compare the served assets with the installed files while the server is running (use its actual bind address if it is not listening on loopback):

```bash
curl -fsS http://127.0.0.1:18080/app.js | sha256sum
sha256sum "$installed/app.js"
```

If the served content matches, try Ctrl+F5 or an InPrivate window. If it does not match, check the listening process using `ss -ltnp` and the server's executable and environment. A browser refresh cannot fix an outdated installed package.

## 9. Permanent systemd service

The manual deployment below uses the existing installation under `/opt/math-md2pdf/.venv` and the dedicated `md2pdf` account from section 6. It replaces the foreground `runuser` command with a system-managed process. Run the following administrative commands as root inside the Linux LXC, not on the Proxmox host.

### 9.1 Prerequisites

Complete sections 2–6, confirm the regression tests pass, and stop the foreground server with Ctrl+C so that port 18080 is free. Check that the service account has a writable home and can execute the correct Pandoc binary. Do not grant it write access to the checkout or virtual environment.

```bash
getent passwd md2pdf
id md2pdf
runuser -u md2pdf -- /opt/math-md2pdf/.venv/bin/pandoc --version
ss -ltnp | grep ':18080' || true
```

The following unit is the configuration provided for LXC 100. It binds to all IPv4 interfaces; for a new installation, start with `127.0.0.1` and change to a LAN address only after restricting access to trusted clients with firewall rules. The service has no authentication or TLS. Avoid hosting it alongside sensitive services where possible.

### 9.2 Create the unit file

If a unit already exists, inspect it with `systemctl cat md2pdf` and back it up before making changes. Edit the deployed systemd file:

```bash
nano /etc/systemd/system/md2pdf.service
```

The `.service` file itself uses INI-style syntax; no separate INI file is required.

```ini
[Unit]
Description=Mathematical Markdown to PDF Conversion Service
After=network.target

[Service]
Type=simple
User=md2pdf
Group=md2pdf
WorkingDirectory=/opt/math-md2pdf
Environment="HOME=/home/md2pdf"
Environment="PATH=/opt/math-md2pdf/.venv/bin:/usr/bin:/bin"
Environment="PYTHONUNBUFFERED=1"
ExecStart=/opt/math-md2pdf/.venv/bin/md2pdf-server --host 0.0.0.0 --port 18080
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
CPUQuota=50%
MemoryMax=2G

[Install]
WantedBy=multi-user.target
```

The explicit PATH is essential: otherwise the server may select Ubuntu 22.04's incompatible `/usr/bin/pandoc`. The home and group settings assume the account created in section 6; check them before starting. The initial CPU limit is half of one CPU core and the memory limit is 2 GiB. For a single-core server, consider appending `--jobs 1 --timeout 120` to ExecStart to limit concurrent conversions; the configuration above uses the application's existing default of two jobs. The unit is not a complete security sandbox and has fewer filesystem protections than the original automated deployment template. Do not use it for untrusted documents. Prefer stronger isolation in a dedicated container for broader use.

### 9.3 Enable and verify

```bash
systemd-analyze verify /etc/systemd/system/md2pdf.service
systemctl daemon-reload
systemctl enable --now md2pdf
systemctl status md2pdf --no-pager
systemctl is-enabled md2pdf
systemctl is-active md2pdf
curl --fail http://127.0.0.1:18080/api/health
```

These checks assume the all-interface or loopback binding. For a LAN-only address, use that address instead. Expect `enabled`, `active` and a successful health response. A health check alone does not prove PDF conversion works: upload a known mathematical Markdown file from a trusted client and inspect the resulting PDF. Access the web interface at `http://<LXC-LAN-IP>:18080/`. You can close SSH once the service is active. Check automatic startup at the next scheduled reboot rather than rebooting a production server just for this test.

### 9.4 Operate the service

| Operation | Command |
|---|---|
| Start | `systemctl start md2pdf` |
| Stop | `systemctl stop md2pdf` |
| Restart | `systemctl restart md2pdf` |
| Status | `systemctl status md2pdf --no-pager` |
| Effective unit | `systemctl cat md2pdf` |
| Enable boot startup | `systemctl enable md2pdf` |
| Disable boot startup | `systemctl disable md2pdf` |
| Recent logs | `journalctl -u md2pdf -n 50 --no-pager` |
| Live logs | `journalctl -u md2pdf -f` |

After editing the unit, execute `systemctl daemon-reload` followed by `systemctl restart md2pdf`. For application changes, follow section 7 (including reinstall and regression tests) before starting the service again. A documentation-only Git pull needs no service restart.

If startup fails, inspect the journal and port occupancy. Some Proxmox LXC setups restrict systemd isolation and resource-control features; do not grant additional container privileges or disable isolation wholesale to make the service start. Consider a dedicated container instead.

### 9.5 Automated installer (v0.1.1)

For new installations, prefer the script over manual unit creation. Install the OS dependencies in section 2 and clone into `/opt/math-md2pdf` as an administrator. The checkout and virtual environment must not be writable by the service account. Stop the foreground server first. Run as root inside the LXC:

```bash
cd /opt/math-md2pdf
bash deploy/install-service.sh --download-pandoc
```

The optional download flag is for amd64 only and obtains the official Pandoc 3.14 archive over HTTPS if the selected binary is missing or below the minimum version. It does not replace `/usr/bin/pandoc`. For an independently verified official SHA-256 digest, supply `PANDOC_SHA256` in the environment; no digest is bundled. Monitor upstream security updates rather than treating 3.14 as a permanent security pin. Other architectures should install a compatible binary themselves. If Pandoc is already compatible, the flag is unnecessary.

The script creates or reuses `.venv`, creates the unprivileged account if needed, reinstalls the package, runs tests and a service-account conversion, backs up an existing unit, installs `deploy/md2pdf.service`, enables it at boot and checks HTTP plus PDF output. No Nginx or Cloudflare settings are touched.

Default bind address and port are `127.0.0.1:8080`. For migration from the existing LXC 100 manual unit, **only if `/etc/default/math-md2pdf` does not yet exist**, explicitly preserve the current address and port:

```bash
bash deploy/install-service.sh --host 0.0.0.0 --port 18080
```

Do not enable all-interface binding until a trusted-client firewall is in place. If a configuration file already exists, inspect it first; the installer does not overwrite it. The generated file is `/etc/default/math-md2pdf`:

```ini
MD2PDF_HOST=127.0.0.1
MD2PDF_PORT=8080
MD2PDF_JOBS=1
```

The active INI-style unit is `/etc/systemd/system/md2pdf.service`. It reads the settings above. After editing the environment file, restart the service; after editing the unit itself, also run `systemctl daemon-reload`. The template follows the manual deployment's basic restrictions and adds a one-job default, task limit and private umask. It is not a hostile-input sandbox. If you use stronger custom hardening, preserve it using a systemd drop-in and review the backup before migrating. Actual LXC startup and limits depend on host systemd/cgroup support.

Verify the running service:

```bash
systemctl is-enabled md2pdf
systemctl is-active md2pdf
bash deploy/check-service.sh http://127.0.0.1:18080
```

Omit the URL for the standard generated configuration. This helper checks HTTP health and makes a real PDF request; it does not prove reboot persistence or security. Check boot startup at the next scheduled reboot. The new installer and updater have not yet been executed under systemd on LXC 100.
