# Deployment notes

For the verified manual LXC setup, upgrade procedure, and Pandoc 3.14 compatibility notes, see [INSTALL.md](../INSTALL.md).

## LXC / systemd

Use `deploy/install-service.sh` from `/opt/math-md2pdf` after installing the OS prerequisites. It reuses `.venv`, checks Pandoc, sets up the dedicated account, runs tests, installs the unit and checks HTTP/PDF output. Pass `--download-pandoc` to obtain the pinned amd64 binary privately if required. Use loopback by default; configure trusted-LAN firewall restrictions first.

For the existing LXC 100 manual service, `bash deploy/update-service.sh http://127.0.0.1:18080` updates the application while retaining the current unit. To migrate to the template, specify `--host 0.0.0.0 --port 18080` when no `/etc/default/math-md2pdf` exists. Review any existing configuration and unit backup. See [INSTALL.md](../INSTALL.md#9-permanent-systemd-service). Automated installation and actual service startup remain to be tested on the target LXC.

Choose a general-purpose LXC, preferably without confidential services or data. Avoid the Proxmox host and production proxy containers. Check free disk space before installing TeX Live and check the intended port with `ss -ltnp`. Keep loopback binding until a trusted-LAN firewall is configured. The service is HTTP only, with no authentication. Do not publish via a public tunnel.

Some unprivileged LXC configurations may not allow all systemd sandbox features. If the service fails at startup, examine `journalctl -u md2pdf -b` and the specific failing directive. Do not disable isolation wholesale or grant container privileges merely to make it start. A separate low-trust LXC or Docker deployment is preferable if protections cannot work.

To stop the service: `sudo systemctl disable --now md2pdf`. To remove it after backing up settings and confirming these paths belong only to this application: remove the unit, `/etc/default/math-md2pdf` and the application checkout and virtual environment, then run `sudo systemctl daemon-reload`. Remove the dedicated service account only if no other service uses it. System TeX packages are not automatically removed.

## Docker

The Dockerfile installs external packages from Debian 13 (trixie), whose Pandoc package meets the minimum version and uses a non-root user. Compose defaults to loopback, a read-only filesystem, temporary storage and resource limits. It does not provide a complete hostile-input sandbox or disable outbound networking. No Docker runtime was available for verification in the initial build environment. Test the image before deployment.

## CLI removal

Remove `~/.local/bin/md2pdf` and `~/.local/bin/md2pdf-server` if they are links to the package venv, and remove `~/.local/share/math-md2pdf/venv`. Restore any backed-up preexisting commands if desired. Native Windows users can remove their application virtual environment and its PATH entry.
