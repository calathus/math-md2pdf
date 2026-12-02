#!/usr/bin/env bash
# Check a selected Pandoc, or explicitly download a pinned official Linux binary.
set -euo pipefail
venv=${1:?Usage: ensure-pandoc.sh VENV [--download]}
mode=${2:-}
[[ $# -le 2 && ( -z "$mode" || "$mode" == --download ) ]] || exit 2
export PATH="$venv/bin:$PATH"
minimum=3.1.11.1
compatible() {
    local version
    version=$(pandoc --version 2>/dev/null | sed -n '1s/^pandoc \([0-9.]*\).*$/\1/p') || return 1
    [[ -n "$version" ]] && dpkg --compare-versions "$version" ge "$minimum"
}
if compatible; then
    pandoc --version | sed -n '1p'
    exit 0
fi
if [[ "$mode" != --download ]]; then
    echo "Pandoc >= $minimum is required. See INSTALL.md or rerun with --download-pandoc." >&2
    exit 1
fi
[[ $(dpkg --print-architecture) == amd64 ]] || { echo 'Automatic download is for amd64 only; install a compatible Pandoc manually.' >&2; exit 1; }
version=${PANDOC_VERSION:-3.14}
[[ "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]] && dpkg --compare-versions "$version" ge "$minimum" || { echo 'Invalid Pandoc version.' >&2; exit 1; }
command -v curl >/dev/null || { echo 'Install curl first.' >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
url="https://github.com/jgm/pandoc/releases/download/$version/pandoc-$version-linux-amd64.tar.gz"
echo "Downloading $url"
curl --fail --location --silent --show-error --retry 2 --proto '=https' -o "$tmp/pandoc.tar.gz" "$url"
if [[ -n ${PANDOC_SHA256:-} ]]; then
    printf '%s  %s\n' "$PANDOC_SHA256" "$tmp/pandoc.tar.gz" | sha256sum --check -
else
    echo 'Note: HTTPS download only; no independently supplied checksum. Set PANDOC_SHA256 to verify an official digest.' >&2
fi
# Extract only the expected executable, not arbitrary archive members.
tar -xOf "$tmp/pandoc.tar.gz" "pandoc-$version/bin/pandoc" > "$tmp/pandoc"
chmod 0755 "$tmp/pandoc"
"$tmp/pandoc" --version | sed -n '1p'
install -m 0755 "$tmp/pandoc" "$venv/bin/pandoc"
hash -r
compatible || { echo 'Installed binary failed version check.' >&2; exit 1; }
