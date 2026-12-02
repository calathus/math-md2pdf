#!/usr/bin/env bash
# Installs into a general-purpose Ubuntu/Debian LXC with systemd; not the Proxmox host.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
for tool in python3 pandoc xelatex systemctl; do
    command -v "$tool" >/dev/null || { echo "Missing $tool; see README.md" >&2; exit 1; }
done
if ! id md2pdf >/dev/null 2>&1; then
    useradd --system --user-group --home-dir /nonexistent --no-create-home --shell /usr/sbin/nologin md2pdf
fi
install -d -m 0755 /opt/math-md2pdf
python3 -m venv /opt/math-md2pdf/venv
/opt/math-md2pdf/venv/bin/python -m pip install "$root"
unit=/etc/systemd/system/md2pdf.service
if [[ -f "$unit" ]]; then cp -a -- "$unit" "$unit.bak.$(date +%s).$$"; fi
install -m 0644 "$root/deploy/md2pdf.service" "$unit"
if [[ ! -e /etc/default/math-md2pdf ]]; then
    printf 'MD2PDF_HOST=127.0.0.1\nMD2PDF_PORT=8080\n' > /etc/default/math-md2pdf
fi
systemctl daemon-reload
systemctl enable md2pdf.service
systemctl restart md2pdf.service
systemctl --no-pager status md2pdf.service
