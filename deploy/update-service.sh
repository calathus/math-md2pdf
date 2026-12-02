#!/usr/bin/env bash
# Update an existing deployment, preserving its service unit, settings and private Pandoc.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
[[ "$root" == /opt/math-md2pdf ]] || { echo 'Expected /opt/math-md2pdf.' >&2; exit 1; }
cd "$root"
[[ $# -le 1 ]] || { echo "Usage: update-service.sh [BASE_URL]" >&2; exit 2; }
if [[ ! -f /etc/default/math-md2pdf && $# -eq 0 ]]; then
    echo "Manual service: pass its URL, e.g. http://127.0.0.1:18080" >&2; exit 2
fi
[[ -x .venv/bin/python ]] || { echo 'Install the service first.' >&2; exit 1; }
[[ $(git branch --show-current) == main ]] || { echo 'Expected main branch.' >&2; exit 1; }
[[ -z $(git status --porcelain --untracked-files=normal) ]] || { echo 'Working tree is not clean; review changes first.' >&2; exit 1; }
systemctl cat md2pdf.service >/dev/null
export PATH="$root/.venv/bin:/usr/sbin:/usr/bin:/sbin:/bin"
command -v runuser >/dev/null || { echo 'Missing runuser (util-linux); service not stopped.' >&2; exit 1; }
bash deploy/ensure-pandoc.sh "$root/.venv"
old=$(git rev-parse HEAD)
git pull --ff-only origin main
printf 'Updating %s -> %s\n' "$old" "$(git rev-parse HEAD)"
systemctl stop md2pdf.service
trap 'echo "Update failed; service may be stopped. See INSTALL.md for recovery. Previous commit: $old" >&2' ERR
# Remove only disposable setuptools build output in this checkout.
rm -rf -- "$root/build"
python -m pip install --force-reinstall --no-cache-dir --no-deps .
python -m unittest discover -s tests -v
runuser -u md2pdf -- env PATH="$PATH" "$root/.venv/bin/python" -c 'from math_md2pdf.converter import convert_text; data, log = convert_text("$x^2$"); assert data.startswith(b"%PDF-")'
systemctl start md2pdf.service
systemctl --no-pager status md2pdf.service
if ! bash deploy/check-service.sh "$@"; then
    systemctl stop md2pdf.service
    echo "Service verification failed; service stopped. Inspect the journal." >&2
    exit 1
fi
trap - ERR
