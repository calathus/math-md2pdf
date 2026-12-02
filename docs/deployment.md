# Deployment notes

## LXC / systemd

Choose a general-purpose LXC, preferably without confidential services or data. Avoid the Proxmox host and production proxy containers. The installer creates the `md2pdf` service account, installs the package into `/opt/math-md2pdf/venv`, copies the unit, and creates `/etc/default/math-md2pdf` if absent. It preserves an existing environment file and backs up an existing unit before replacement. A previous package can be upgraded by rerunning the installer from the new trusted checkout.

Check free disk space before installing TeX Live. The package set is much larger than the application. Check whether port 8080 is free with `ss -ltnp`. Keep the default loopback binding until the LAN firewall is configured. The service is HTTP only. If a reverse proxy is used, keep it restricted to authorized trusted clients and set request size and timeout controls. Do not publish via a public Cloudflare tunnel.

Some unprivileged LXC configurations may not allow all systemd sandbox features. If the service fails at startup, examine `journalctl -u md2pdf -b` and the specific failing directive. Do not disable isolation wholesale or grant container privileges merely to make it start. A separate low-trust LXC or Docker deployment is preferable if protections cannot work.

To stop the service: `sudo systemctl disable --now md2pdf`. To remove it after backing up settings: remove the unit, `/etc/default/math-md2pdf` and `/opt/math-md2pdf`, then run `sudo systemctl daemon-reload`. Remove the dedicated service account only if no other service uses it. System TeX packages are not automatically removed.

## Docker

The Dockerfile installs external packages from Debian and uses a non-root user. Compose defaults to loopback, a read-only filesystem, temporary storage and resource limits. It does not provide a complete hostile-input sandbox or disable outbound networking. No Docker runtime was available for verification in the initial build environment. Test the image before deployment.

## CLI removal

Remove `~/.local/bin/md2pdf` and `~/.local/bin/md2pdf-server` if they are links to the package venv, and remove `~/.local/share/math-md2pdf/venv`. Restore any backed-up preexisting commands if desired. Native Windows users can remove their application virtual environment and its PATH entry.
