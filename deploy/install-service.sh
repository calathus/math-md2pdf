#!/usr/bin/env bash
# Ubuntu/Debian, inside the LXC, not on the Proxmox host. Run from trusted root-owned checkout.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
[[ "$root" == /opt/math-md2pdf ]] || { echo 'Clone into /opt/math-md2pdf first.' >&2; exit 1; }
unit=/etc/systemd/system/md2pdf.service
conf=/etc/default/math-md2pdf
venv="$root/.venv"
host= port= download=
while (($#)); do
    case "$1" in
        --host) host=${2:?Missing host}; shift 2;;
        --port) port=${2:?Missing port}; shift 2;;
        --download-pandoc) download=--download; shift;;
        *) echo "Unknown option: $1" >&2; exit 2;;
    esac
done
[[ -z "$host" || "$host" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Use an IPv4 bind address.' >&2; exit 2; }
if [[ -n "$port" ]]; then
    [[ "$port" =~ ^[1-9][0-9]{0,4}$ ]] && ((port >= 1024 && port <= 65535)) || { echo 'Use port 1024–65535.' >&2; exit 2; }
fi
# Avoid silently changing an existing manually configured service's address.
if [[ -f "$unit" && ! -f "$conf" && ( -z "$host" || -z "$port" ) ]]; then
    echo 'Existing manual service: specify both --host and --port to preserve its address.' >&2; exit 1
fi
if [[ -f "$conf" && ( -n "$host" || -n "$port" ) ]]; then
    echo "Existing $conf is preserved; edit it manually to change the address." >&2; exit 1
fi
export PATH="/usr/sbin:/usr/bin:/sbin:/bin"
for tool in python3 xelatex systemctl runuser curl; do
    command -v "$tool" >/dev/null || { echo "Missing $tool; see INSTALL.md" >&2; exit 1; }
done
if ! id md2pdf >/dev/null 2>&1; then
    useradd --system --user-group --create-home --home-dir /home/md2pdf --shell /usr/sbin/nologin md2pdf
fi
# Legacy installer used a nonexistent home; migrate only that known case.
if [[ $(getent passwd md2pdf | cut -d: -f6) == /nonexistent ]]; then
    usermod -d /home/md2pdf md2pdf
fi
[[ $(getent passwd md2pdf | cut -d: -f6) == /home/md2pdf ]] || { echo 'Unexpected md2pdf home; adapt service manually.' >&2; exit 1; }
getent group md2pdf >/dev/null || { echo 'Missing md2pdf group.' >&2; exit 1; }
install -d -m 0750 -o md2pdf -g md2pdf /home/md2pdf
[[ -x "$venv/bin/python" ]] || python3 -m venv "$venv"
export PATH="$venv/bin:/usr/sbin:/usr/bin:/sbin:/bin"
bash "$root/deploy/ensure-pandoc.sh" "$venv" ${download:+"$download"}
# Stop before replacing the installed package; leave stopped if tests fail.
if systemctl is-active --quiet md2pdf.service; then systemctl stop md2pdf.service; fi
cd "$root"
# Remove only disposable setuptools build output in this checkout.
rm -rf -- "$root/build"
"$venv/bin/python" -m pip install --force-reinstall --no-cache-dir --no-deps .
"$venv/bin/python" -m unittest discover -s tests -v
runuser -u md2pdf -- env PATH="$PATH" "$venv/bin/python" -c 'from math_md2pdf.converter import convert_text; data, log = convert_text("$x^2$"); assert data.startswith(b"%PDF-")'
if [[ -f "$unit" ]]; then cp -a -- "$unit" "$unit.bak.$(date +%s).$$"; fi
if [[ ! -e "$conf" ]]; then
    (umask 022; printf 'MD2PDF_HOST=%s\nMD2PDF_PORT=%s\nMD2PDF_JOBS=1\n' "${host:-127.0.0.1}" "${port:-8080}" > "$conf")
fi
install -m 0644 "$root/deploy/md2pdf.service" "$unit"
systemctl daemon-reload
systemctl enable --now md2pdf.service
systemctl --no-pager status md2pdf.service
if ! bash "$root/deploy/check-service.sh"; then
    systemctl stop md2pdf.service
    echo "Service verification failed; service stopped. Inspect the journal." >&2
    exit 1
fi
