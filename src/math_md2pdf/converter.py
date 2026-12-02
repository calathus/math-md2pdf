"""Single conversion engine for CLI and trusted-user LAN web service."""
from __future__ import annotations

import os
import re
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
from dataclasses import dataclass

RESOURCES = Path(__file__).resolve().parent / "resources"
READER = "markdown+tex_math_dollars+tex_math_single_backslash+tex_math_double_backslash"
MAX_INPUT = 1024 * 1024
MIN_PANDOC = (3, 1, 11, 1)
MIN_PANDOC_TEXT = ".".join(map(str, MIN_PANDOC))


class ConversionError(RuntimeError):
    """Pandoc failed, a dependency is missing, or a time limit was exceeded."""


@dataclass(frozen=True)
class Options:
    format: str = "pdf"
    paper: str = "letter"
    font: str = "11pt"
    margin: str = "1in"
    normalize: bool = True
    toc: bool = False
    number_sections: bool = False
    timeout: int = 120

    def __post_init__(self):
        for name, allowed in {
            "format": {"pdf", "tex"}, "paper": {"letter", "a4"},
            "font": {"10pt", "11pt", "12pt"}, "margin": {"0.75in", "1in", "1.25in"},
        }.items():
            if getattr(self, name) not in allowed:
                raise ValueError(f"Invalid {name}: {getattr(self, name)!r}")
        if not 1 <= self.timeout <= 600:
            raise ValueError("Timeout must be between 1 and 600 seconds")


def check_dependencies(*, pdf: bool = True) -> str:
    """Return the selected Pandoc path or fail with an actionable error."""
    private = Path(sys.executable).parent / ("pandoc.exe" if os.name == "nt" else "pandoc")
    pandoc = str(private) if private.is_file() else shutil.which("pandoc")
    if not pandoc:
        raise ConversionError("Pandoc is not installed or not on PATH; see INSTALL.md")
    try:
        result = subprocess.run([pandoc, "--version"], capture_output=True,
                                text=True, encoding="utf-8", errors="replace", timeout=10)
        match = re.match(r"pandoc\s+(\d+(?:\.\d+)+)", result.stdout)
        if result.returncode or not match:
            raise ConversionError("Could not determine Pandoc version; see INSTALL.md")
        version = tuple(map(int, match.group(1).split(".")))
        if version < MIN_PANDOC:
            raise ConversionError(f"Pandoc {match.group(1)} is unsupported; require >= "
                                  f"{MIN_PANDOC_TEXT} (3.14 tested). See INSTALL.md.")
    except (OSError, subprocess.TimeoutExpired) as exc:
        raise ConversionError(f"Could not check Pandoc: {exc}") from exc
    if pdf and not shutil.which("xelatex"):
        raise ConversionError("XeLaTeX is not installed or not on PATH")
    return pandoc


def _run(args: list[str], cwd: Path, timeout: int, env: dict[str, str]) -> str:
    try:
        proc = subprocess.Popen(args, cwd=cwd, env=env, stdin=subprocess.DEVNULL,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                start_new_session=(os.name == "posix"))
    except OSError as exc:
        raise ConversionError(f"Could not start Pandoc: {exc}") from exc
    try:
        log, _ = proc.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        if os.name == "posix":
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        else:
            proc.kill()
        proc.communicate()
        raise ConversionError(f"Conversion exceeded {timeout} seconds") from None
    text = log.decode("utf-8", errors="replace")
    if proc.returncode:
        raise ConversionError(text[-16000:] or f"Pandoc exited with status {proc.returncode}")
    return text


def _convert(source: Path, target: Path, opt: Options, *, web: bool,
             defaults: Path | None = None) -> str:
    pandoc = check_dependencies(pdf=opt.format == "pdf")
    args = [pandoc, "--defaults", str(defaults or RESOURCES / "defaults.yaml"),
            "--from", READER + ("-raw_tex-raw_html-raw_attribute" if web else ""),
            "--standalone", "--variable", f"papersize={opt.paper}",
            "--variable", f"fontsize={opt.font}", "--variable", f"geometry=margin={opt.margin}"]
    if opt.normalize:
        args += ["--lua-filter", str(RESOURCES / "fix-math.lua")]
    if web:
        args += ["--sandbox", "--lua-filter", str(RESOURCES / "web-safety.lua")]
    if opt.toc:
        args += ["--toc"]
    if opt.number_sections:
        args += ["--number-sections"]
    if opt.format == "pdf":
        args += ["--pdf-engine=xelatex", "--pdf-engine-opt=-no-shell-escape"]
    else:
        args += ["--to=latex"]
    args += ["--output", str(target), str(source)]
    env = os.environ.copy()
    if web:
        # Restrict TeX file access and avoid exposing the server environment to it.
        env = {k: v for k, v in env.items() if k in {"PATH", "LANG", "LC_ALL", "SYSTEMROOT", "WINDIR", "TEMP", "TMP"}}
        env.update(HOME=str(source.parent), TEXMFHOME=str(source.parent / "texmf"),
                   XDG_CONFIG_HOME=str(source.parent), openin_any="p", openout_any="p",
                   TMPDIR=str(source.parent))
    return _run(args, source.parent, opt.timeout, env)


def convert_file(source: Path, output: Path, opt: Options = Options(), *,
                 defaults: Path | None = None) -> str:
    """Convert a trusted local file; replace output only on successful conversion."""
    source, output = source.resolve(), output.resolve()
    if not source.is_file():
        raise ConversionError(f"Input not found: {source}")
    if source == output:
        raise ConversionError("Input and output must be different files")
    if not output.parent.is_dir():
        raise ConversionError(f"Output directory does not exist: {output.parent}")
    if defaults is not None:
        defaults = defaults.resolve()
    with tempfile.TemporaryDirectory(prefix=".md2pdf-", dir=output.parent) as tmp:
        target = Path(tmp) / f"result.{opt.format}"
        log = _convert(source, target, opt, web=False, defaults=defaults)
        if not target.is_file() or not target.stat().st_size:
            raise ConversionError("Pandoc did not produce a nonempty output file")
        os.replace(target, output)
    return log


def convert_text(text: str, opt: Options = Options()) -> tuple[bytes, str]:
    """Convert a trusted LAN user's text in a fresh private working directory."""
    data = text.encode("utf-8")
    if not data.strip() or len(data) > MAX_INPUT:
        raise ValueError("Input must be nonempty and no larger than 1 MiB")
    with tempfile.TemporaryDirectory(prefix="md2pdf-web-") as tmp:
        folder = Path(tmp)
        source, target = folder / "input.md", folder / f"result.{opt.format}"
        source.write_bytes(data)
        log = _convert(source, target, opt, web=True)
        if not target.is_file() or not target.stat().st_size:
            raise ConversionError("Pandoc did not produce output")
        if target.stat().st_size > 32 * 1024 * 1024:
            raise ConversionError("Output exceeds the 32 MiB web limit")
        return target.read_bytes(), log
