#!/usr/bin/env bash
# User-level installation on Ubuntu/Debian/WSL; run from a trusted checkout.
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
venv="$HOME/.local/share/math-md2pdf/venv"
[[ $# -le 1 && ( $# -eq 0 || "$1" == --download-pandoc ) ]] || { echo "Usage: install.sh [--download-pandoc]" >&2; exit 2; }
for tool in python3 xelatex; do
    if ! command -v "$tool" >/dev/null; then
        echo "Missing $tool. See README.md for apt commands." >&2; exit 1
    fi
done
[[ -x "$venv/bin/python" ]] || python3 -m venv "$venv"
if [[ ${1:-} == --download-pandoc ]]; then
    bash "$root/deploy/ensure-pandoc.sh" "$venv" --download
else
    bash "$root/deploy/ensure-pandoc.sh" "$venv"
fi
"$venv/bin/python" -m pip install "$root"
mkdir -p "$HOME/.local/bin"
for name in md2pdf md2pdf-server; do
    dest="$HOME/.local/bin/$name"
    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ "$(readlink "$dest" || true)" != "$venv/bin/$name" ]]; then
            backup="$dest.bak.$(date +%s).$$"
            mv -- "$dest" "$backup"
            echo "Backed up $dest to $backup"
        fi
    fi
    ln -sfn -- "$venv/bin/$name" "$dest"
done
printf 'Installed. Ensure $HOME/.local/bin is on PATH.\n'
