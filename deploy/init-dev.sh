#!/usr/bin/env bash
# math-md2pdf: initialize a local Linux/WSL development environment.
# No sudo, global package installation, service changes, or .env sourcing.
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
VENV="$ROOT/.venv"
MIN_PANDOC=3.1.11.1
PINNED_PANDOC=3.14
DOWNLOAD=0
PIP_ONLINE=0
RUN_TESTS=0
TMP_DIR=""

say() { printf '[init-dev] %s\n' "$*"; }
die() { printf '[init-dev] ERROR: %s\n' "$*" >&2; exit 1; }
cleanup() { if [[ -n "$TMP_DIR" ]]; then rm -rf -- "$TMP_DIR"; fi; }
trap cleanup EXIT
usage() {
    cat <<'HELP'
Usage: bash deploy/init-dev.sh [options]
  --download-pandoc       Download pinned Pandoc 3.14 only if needed
                          (Linux x86_64/aarch64; SHA-256 verified).
  --allow-pip-downloads   Permit pip to fetch build requirements.
                          By default pip uses only local build tools.
  --test                  Run the existing unittest regression suite.
  -h, --help              Show help.

Creates/reuses .venv and installs the local project. Does not change
system packages, service configuration, or production deployment.
HELP
}
while (( $# )); do
    case "$1" in
        --download-pandoc) DOWNLOAD=1 ;;
        --allow-pip-downloads) PIP_ONLINE=1 ;;
        --test) RUN_TESTS=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Unknown option: $1 (see --help)" ;;
    esac
    shift
done

cd "$ROOT"
[[ -f pyproject.toml ]] || die "No pyproject.toml at $ROOT; place this script in the repository's deploy/ directory."
[[ $(uname -s) == Linux ]] || die 'This script supports Linux/WSL only.'
[[ $EUID != 0 ]] || die 'Run as your normal development user, not root.'

check_python() {
    "$1" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' \
        || die "Python 3.10 or newer is required: $1"
}
if [[ -L "$VENV" ]]; then
    die '.venv is a symbolic link; inspect it before initializing.'
fi
if [[ -e "$VENV" ]]; then
    [[ -f "$VENV/pyvenv.cfg" && -x "$VENV/bin/python" ]] \
        || die 'Existing .venv is not a usable virtual environment; left unchanged.'
    say "Reusing $VENV"
else
    command -v python3 >/dev/null || die 'Python 3.10+ is required.'
    check_python python3
    say "Creating $VENV"
    python3 -m venv "$VENV" || die 'Could not create .venv. Check python3-venv and ensurepip; inspect any partial directory before retrying.'
fi
PY="$VENV/bin/python"
check_python "$PY"
"$PY" -c 'import sys; from pathlib import Path; assert sys.prefix != sys.base_prefix and Path(sys.prefix).resolve() == Path(sys.argv[1]).resolve()' "$VENV" \
    || die 'The selected Python does not belong to this virtual environment.'
export PATH="$VENV/bin:$PATH"
export VIRTUAL_ENV="$VENV"
unset PYTHONHOME PYTHONPATH || true
hash -r

# Compare numeric version components, not strings (3.1.3 < 3.1.11.1).
pandoc_compatible() {
    local executable=$1 line
    [[ -n "$executable" && -x "$executable" ]] || return 1
    line=$("$executable" --version) || return 1
    "$PY" - "$MIN_PANDOC" "$line" <<'PYTHON'
import re, sys
match = re.match(r"pandoc\s+(\d+(?:\.\d+)+)(?:\s|$)", sys.argv[2])
if not match:
    sys.exit(1)
a = tuple(map(int, match.group(1).split('.')))
b = tuple(map(int, sys.argv[1].split('.')))
n = max(len(a), len(b))
sys.exit(0 if a + (0,) * (n-len(a)) >= b + (0,) * (n-len(b)) else 1)
PYTHON
}

install_private_pandoc() {
    local arch sha asset url candidate target
    case "$(uname -m)" in
        x86_64|amd64)
            arch=amd64
            sha=c5f4720cdefb3f7bdc5d07202ef579feef0d1370773c873804dd8fdaa8c4f1b8 ;;
        aarch64|arm64)
            arch=arm64
            sha=c692f3d78a415741bbbac4cdbbbe26fa7edca1f43d2301b982fbf4009cc8cf7f ;;
        *) die 'No pinned Pandoc archive for this architecture; see INSTALL.md.' ;;
    esac
    # Digests: https://github.com/jgm/pandoc/releases/tag/3.14
    for tool in curl sha256sum tar install mktemp; do
        command -v "$tool" >/dev/null || die "Required download tool missing: $tool"
    done
    asset="pandoc-${PINNED_PANDOC}-linux-${arch}.tar.gz"
    url="https://github.com/jgm/pandoc/releases/download/${PINNED_PANDOC}/${asset}"
    TMP_DIR=$(mktemp -d)
    say "Downloading $asset (explicitly authorized)"
    curl --fail --location --silent --show-error --proto '=https' \
        --proto-redir '=https' --connect-timeout 20 --max-time 600 \
        --output "$TMP_DIR/$asset" "$url"
    printf '%s  %s\n' "$sha" "$TMP_DIR/$asset" | sha256sum --check - \
        || die 'Pandoc archive checksum mismatch; nothing installed.'
    mkdir -p "$TMP_DIR/unpack"
    tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR/unpack" --no-same-owner \
        -- "pandoc-${PINNED_PANDOC}/bin/pandoc"
    candidate="$TMP_DIR/unpack/pandoc-${PINNED_PANDOC}/bin/pandoc"
    pandoc_compatible "$candidate" || die 'Downloaded Pandoc is not compatible or cannot run.'
    target="$VENV/bin/pandoc"
    # Stage a sibling file and replace the destination atomically. Never
    # follow a preexisting symlink to a system executable when writing.
    local staged
    staged=$(mktemp "$VENV/bin/.pandoc.XXXXXX")
    if ! install -m 0755 -- "$candidate" "$staged" || ! mv -fT -- "$staged" "$target"; then
        rm -f -- "$staged"
        die 'Unable to install private Pandoc.'
    fi
    hash -r
    say "Private Pandoc installed at $target"
}

say "Python: $("$PY" --version) ($PY)"
PANDOC=$(command -v pandoc || true)
if ! pandoc_compatible "$PANDOC"; then
    say "Pandoc missing or below $MIN_PANDOC: ${PANDOC:-not found}"
    if (( DOWNLOAD )); then
        install_private_pandoc
    else
        die 'Rerun with --download-pandoc to install a compatible private executable, or follow INSTALL.md.'
    fi
fi
PANDOC=$(command -v pandoc || true)
pandoc_compatible "$PANDOC" || die 'Selected Pandoc still fails the version check.'
say "Pandoc: $PANDOC"
"$PANDOC" --version | sed -n '1p'
command -v xelatex >/dev/null || die 'XeLaTeX missing. Install the TeX prerequisites documented in INSTALL.md separately.'
xelatex --version | sed -n '1p'
"$PY" -m pip --version || die 'pip missing from .venv; check ensurepip.'

# Install the actual project into .venv, using the normal packaging workflow.
# Ignore user pip configuration and avoid network access by default.
if (( PIP_ONLINE )); then
    say 'Installing project; pip build dependency downloads explicitly allowed.'
    PIP_CONFIG_FILE=/dev/null "$PY" -m pip --isolated --disable-pip-version-check --require-virtualenv install .
else
    say 'Installing project with local build tools only.'
    PIP_CONFIG_FILE=/dev/null "$PY" -m pip --isolated --disable-pip-version-check --require-virtualenv \
        install --no-index --no-build-isolation . \
        || die 'Local package build failed. Inspect the output; if build dependencies are missing, rerun with --allow-pip-downloads.'
fi
[[ -x "$VENV/bin/md2pdf" && -x "$VENV/bin/md2pdf-server" ]] \
    || die 'Expected installed CLI/server entry points are missing.'
"$VENV/bin/md2pdf" --version
say 'No .env file created or sourced; .venv/bin supplies the executable PATH.'

if (( RUN_TESTS )); then
    say 'Running existing regression tests (local loopback may be required).'
    "$PY" -m unittest discover -s tests -v
else
    say 'Regression tests NOT RUN (pass --test to execute them).'
fi
say 'Development initialization completed.'
printf 'Activate: source %q\n' "$VENV/bin/activate"
printf 'Tests:    python -m unittest discover -s tests -v\n'
