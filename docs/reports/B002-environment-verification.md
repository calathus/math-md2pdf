# B002 — Development Environment Initialization and Verification

- Date 2026-12-02 · Status complete, awaiting human review
- Repository `/home/calathus/Projects/math-md2pdf` · Branch `main` · Revision `037bcfbccf6c242b758a051d12f2b40df1d11ddc`
- Authority user acceptance of B001 and explicit authorization of B002 on 2026-12-02 · Procedure [AGENTS.md](../../AGENTS.md) and [VERIFICATION.md](../VERIFICATION.md)

## Summary

The existing Linux `.venv` selected the private Pandoc 3.14, XeLaTeX from TeX Live 2023, and the installed math-md2pdf 0.1.1 package. All **19 regression tests passed in 7.574 s with zero skips**. The installed CLI produced a valid PDF and standalone LaTeX, and `--strict-math` preserved literal math escapes in LaTeX and produced a valid PDF from a literal-underscore fixture.

The Linux initializer and the existing native Windows PowerShell installer were reviewed. Both setup procedures are documented in `INSTALL.md` and `README.md`. Native Windows execution remains unverified. The accepted B001 report was preserved byte for byte.

## Scope and environment

`pwd` and `git rev-parse --show-toplevel` both returned `/home/calathus/Projects/math-md2pdf`. `git branch --show-current` returned `main`, and `git rev-parse HEAD` returned the revision above. The startup status was recorded under Working-tree preservation. The user reported successful initialization before this task. The commands below verify the resulting environment directly.

| Component | Observed locally |
|---|---|
| Host | Ubuntu 24.04.3 LTS, Linux 7.0.0-43-generic, x86_64 |
| Python and pip | `.venv/bin/python`, Python 3.12.3, pip 24.0, virtual environment prefix in the checkout. Neither `setuptools` nor `wheel` was installed in this `.venv` when checked. |
| Pandoc | `.venv/bin/pandoc`, 3.14, advertises `--sandbox`. Both the `.venv` PATH and the application's dependency selection resolved to this binary. |
| XeLaTeX | `/usr/bin/xelatex`, XeTeX 3.141592653-2.6-0.999995, TeX Live 2023/Debian |
| Installed application | `.venv/bin/md2pdf --version` returned `0.1.1`. The import resolved under `.venv/lib/python3.12/site-packages/math_md2pdf`, with all ten package files matching the checked-out source and resources byte for byte. |
| PDF inspection | `/usr/bin/pdfinfo` and `/usr/bin/pdftotext`, Poppler 24.02.0 |
| Windows | Linux host. Neither `pwsh` nor `powershell` was available on PATH. |

## Observed architecture and changes

- [`deploy/init-dev.sh`](../../deploy/init-dev.sh) is the Linux/WSL initializer. It requires a normal Linux user, creates or validates the checkout `.venv`, puts `.venv/bin` first on PATH, and checks Python, Pandoc, and XeLaTeX (`deploy/init-dev.sh:44–90,134–150`). The optional download path selects Pandoc 3.14 for x86_64 or aarch64, verifies the archive against a pinned SHA-256, and installs the private executable through a temporary sibling file (`deploy/init-dev.sh:92–132`). The default install uses `--no-index --no-build-isolation`. `--allow-pip-downloads` enables pip's normal build workflow, and `--test` runs the existing suite (`deploy/init-dev.sh:152–176`). Syntax and help were verified. The body of the initializer and its download modes were reviewed statically for B002.
- [`deploy/install.ps1`](../../deploy/install.ps1) is the repository's existing native Windows path. It checks that Python, Pandoc, and XeLaTeX are on PATH and rejects Pandoc below 3.1.11.1. It creates `%LOCALAPPDATA%\math-md2pdf\venv`, installs the checkout with ordinary pip build behavior, and prints the `Scripts` path (`deploy/install.ps1:1–17`). The guide supplies a separate test command using that venv's Python. These are source observations.
- [`INSTALL.md`](../../INSTALL.md) and [`README.md`](../../README.md) now document the prerequisites, invocation, download flags, environment selection, and test procedure for both setups. `AGENTS.md`, `docs/DEVELOPMENT_PLAN.md`, and `docs/PROGRESS.md` record the user's B001 acceptance, B002 authorization and completion, and the review gate.

## Requirements traceability

| B002 requirement | Status | Evidence |
|---|---|---|
| Review Linux and Windows initialization | confirmed | Linux source, syntax, and help reviewed. Existing Windows installer reviewed statically. |
| Document setup in README and INSTALL | confirmed | Both guides describe Linux/WSL2 and native Windows paths and their different venv locations. |
| Execute 19 regressions in the initialized `.venv` | confirmed | V04, all 19 passed with no skips. Python imported the installed package. |
| Verify PDF, LaTeX, and strict math | confirmed | V05–V07, installed CLI and temporary synthetic fixtures. |
| Preserve B001 and the application and deployment baseline | confirmed | V11, B001 report and initializer hashes matched startup, with only the requested documentation changes. |
| Create the B002 report and update task records | confirmed | This report, `AGENTS.md`, `docs/DEVELOPMENT_PLAN.md`, and `docs/PROGRESS.md`. |

## Existing interface and deployment traceability

| Area | Evidence | Applicability |
|---|---|---|
| CLI and HTTP | `pyproject.toml:14–16` registers the installed entry points. CLI smoke checks and `tests/test_web.py` exercised the existing interfaces. | B002 adds runtime evidence for compatible dependencies. The full contract review remains in the accepted [B001 report](B001-baseline-audit.md). |
| Production deployment | The B002 setup review covered `deploy/init-dev.sh` and the per-user `deploy/install.ps1`. V11 checked repository changes. | The static production review is in B001. Production and native Windows runtime checks were outside this Linux verification. |

## Verification

| ID | Command or method | Expected | Observed / exit status | Result |
|---|---|---|---|---|
| V01 | `pwd`, `git rev-parse --show-toplevel`, `git branch --show-current`, `git rev-parse HEAD`, `git --no-optional-locks status --short --untracked-files=all` | Correct repository and known starting state | Exit 0. Exact revision and pre-existing changes recorded. | PASS |
| V02 | `.venv/bin/pandoc --version`, `.venv/bin/md2pdf --version`, `xelatex --version`, installed-package check through `.venv/bin/python -B -` | Compatible installed tools and package | Exit 0. Pandoc 3.14 was selected by PATH and `check_dependencies()`. Application version 0.1.1 and package/resource bytes matched the checkout. | PASS |
| V03 | Read `tests/test_converter.py` and `tests/test_web.py`. | Existing suite identified and safe to run locally | 11 engine/option tests and eight HTTP tests. HTTP server binds `127.0.0.1` at an ephemeral port and shuts down in `tearDownClass`. | PASS |
| V04 | Existing unittest command shown below | 19 tests passing with no skips | First sandbox run exited 1 after 11 passes and a socket permission error in HTTP setup. Approved rerun exited 0, `Ran 19 tests in 7.574s`, `OK`, zero skips. | PASS |
| V05 | `.venv/bin/md2pdf <tmp>/math.md -o <tmp>/math.pdf`, then `pdfinfo` and `pdftotext` | Valid readable PDF with expected text | Exit 0 for all commands. `%PDF-` signature, one page, and the expected synthetic text were confirmed. | PASS |
| V06 | `.venv/bin/md2pdf <tmp>/math.md -o <tmp>/math.tex` | Standalone LaTeX with input math preserved | Exit 0. Output had `\documentclass`, document boundaries, and checks for dollar and both backslash delimiter families. | PASS |
| V07 | Repeat V06 with `--strict-math` and a distinct output path. Also convert a separate literal-underscore fixture to PDF in strict mode. | Default normalization repairs known escapes. Strict mode preserves them and supports PDF output. | Both conversions and the final PDF check exited 0. Default TeX repaired `\sum\_`, `f\*g`, and `f\_g`. Strict TeX preserved them. The strict PDF contained the literal underscore between math italic letters. Synthetic input bytes were preserved and temporary files removed. | PASS |
| V08 | Existing loopback HTTP regression tests | UI assets, health, PDF and LaTeX, and existing validation cases | Exit 0 for the suite. Observed asset and healthy dependency 200 responses, mocked incompatible dependency 503, HTTP PDF and LaTeX 200, and existing 400/413/415 validations. | PASS for existing regression coverage |
| V09 | Existing limits, image, metadata, and web PDF regression tests | Existing safety checks exercise real tooling | Exit 0 for the suite. The installed tools reached the web conversion path in B002. | PASS for existing regression coverage |
| V10 | Scope comparison with B001 | Production deployment checks performed only under separate authority | B002 used the previously initialized development environment. The B001 static production trace remains the reference. | NOT APPLICABLE to B002 |
| V11 | Initial and final Git status, `git diff --check`, `sha256sum` comparison | Requested documentation only, baseline and existing scripts preserved | The revision stayed fixed. The final paths and original hashes are recorded below. | PASS |
| V12 | Review B002 report and task records | Evidence, limitations, and review gate documented | Deliverables checked against the user authorization and report template. | PASS |
| Linux initializer syntax and help | `bash -n deploy/init-dev.sh` and `bash deploy/init-dev.sh --help` | Syntax accepted and documented flags present | Exit 0. Help lists `--download-pandoc`, `--allow-pip-downloads`, and `--test`. | PASS |
| Linux initializer execution | Fresh or repeat installation and download branch | Verify initialization side effects from a new execution | The user supplied a working `.venv`. B002 used it directly, and the verification policy limits this run to existing dependencies. | NOT RUN |
| Native Windows installer execution | Run `deploy/install.ps1` under Windows | Observe native Windows installation | Static review on Linux. No Windows execution environment was available. | NOT RUN |

The regression command ran from the repository root. `PYTHONPATH` and `PYTHONHOME` were removed so the suite used the installed package, and the temporary HTTP server used direct loopback connections.

```bash
env -u PYTHONPATH -u PYTHONHOME PATH="$PWD/.venv/bin:$PATH" \
  PYTHONDONTWRITEBYTECODE=1 NO_PROXY=127.0.0.1 no_proxy=127.0.0.1 \
  .venv/bin/python -B -m unittest discover -s tests -v
```

The smoke runners used the same `.venv` PATH and `TemporaryDirectory` under `/tmp`. The first Markdown fixture used `$x^2+1$`, `\(y+2\)`, `\\(w+4\\)`, dollar and backslash display equations, an exported summation with escapes, and `$f\_g$`. The second fixture used only `$f\_g$` as its math input. Its PDF initially failed an ASCII text assertion because Poppler extracted `𝑓_𝑔` with mathematical italic letters. The rerun compared the same text after Unicode NFKC normalization and passed. The LaTeX checks compared the literal escapes directly.

The 19 passes are from B002 on this host. B001's original result and the separate release measurements in [TESTED.md](../../TESTED.md) remain historical records.

## Findings and risks

| ID | Severity | Evidence | Impact | Recommendation |
|---|---|---|---|---|
| F-01 | Low | `deploy/init-dev.sh:152–161`, `pyproject.toml:1–3`, `.venv` package inventory | The initialized environment runs the application and tests. Its missing local setuptools means the default no-build-isolation reinstall needs build tools provisioned first. | The documented Linux procedure explains when to opt in to pip build downloads. |
| F-02 | Low | `deploy/install.ps1:4–17`, Linux host inventory | Windows uses a per-user environment and normal pip build behavior. Static review establishes the commands and paths, with runtime behavior still open. | Record any Windows execution separately if authorized and available. |

## Decisions, deviations and limitations

- Reused the user's initialized `.venv`. The bootstrap installation, pinned archive download, and fresh offline build were outside the observed runtime checks. The report describes checksum handling from source.
- Used an approved rerun of the existing suite after the sandbox blocked creation of its loopback socket. The temporary server bound only to `127.0.0.1` and the suite shut it down.
- Used the existing native Windows installer as the Windows setup path because it was the only PowerShell installer in the checkout. Windows results are static only.

## Working-tree preservation

Initial `git --no-optional-locks status --short --untracked-files=all` showed ` M docs/PROGRESS.md`, `?? deploy/init-dev.sh`, and `?? docs/reports/B001-baseline-audit.md`. Final status at the same revision was:

```text
 M AGENTS.md
 M INSTALL.md
 M README.md
 M docs/DEVELOPMENT_PLAN.md
 M docs/PROGRESS.md
?? deploy/init-dev.sh
?? docs/reports/B001-baseline-audit.md
?? docs/reports/B002-environment-verification.md
```

The pre-existing Linux initializer and B001 report remained untracked and retained their startup SHA-256 hashes.

```text
4c5b151785e2e36c41ea671cec7957ea29bd7ef6070b603e03f03c7a8df03967  docs/reports/B001-baseline-audit.md
ef236ab5a723af22c55fb859175682dde8ef95d0d3b55a5948c6a62793708142  deploy/init-dev.sh
```

The conversion engine, HTTP API, application tests, Windows installer, and production deployment configuration were preserved. Temporary smoke files were removed and no commit was created.

## Next steps and review gate

B002 is complete and awaiting human review. Any follow-on work requires separate user authorization.
