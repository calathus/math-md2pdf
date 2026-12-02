from __future__ import annotations
import argparse
from pathlib import Path
import sys
from . import __version__
from .converter import ConversionError, Options, convert_file


def main(argv=None):
    parser = argparse.ArgumentParser(description="Convert mathematical Markdown to PDF or LaTeX")
    parser.add_argument("input", type=Path)
    parser.add_argument("output", nargs="?", type=Path)
    parser.add_argument("-o", "--output", dest="output_flag", type=Path)
    parser.add_argument("--format", choices=["pdf", "tex"])
    parser.add_argument("--paper", choices=["letter", "a4"], default="letter")
    parser.add_argument("--font", choices=["10pt", "11pt", "12pt"], default="11pt")
    parser.add_argument("--margin", choices=["0.75in", "1in", "1.25in"], default="1in")
    parser.add_argument("--strict-math", action="store_true", help="Disable AI-export math repair")
    parser.add_argument("--toc", action="store_true")
    parser.add_argument("--number-sections", action="store_true")
    parser.add_argument("--timeout", type=int, default=120)
    parser.add_argument("--defaults", type=Path, help="Trusted local Pandoc defaults YAML")
    parser.add_argument("--version", action="version", version=__version__)
    args = parser.parse_args(argv)
    if args.output and args.output_flag:
        parser.error("Specify output only once")
    output = args.output_flag or args.output
    fmt = args.format or ("tex" if output and output.suffix.lower() == ".tex" else "pdf")
    output = output or args.input.with_suffix("." + fmt)
    if output.suffix.lower() != "." + fmt:
        parser.error("Output extension must match format")
    try:
        opts = Options(fmt, args.paper, args.font, args.margin, not args.strict_math,
                       args.toc, args.number_sections, args.timeout)
        log = convert_file(args.input, output, opts, defaults=args.defaults)
        if log.strip():
            print(log.rstrip(), file=sys.stderr)
        print(f"Generated: {output}")
        return 0
    except (ConversionError, ValueError, OSError) as exc:
        print(f"Conversion failed: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
