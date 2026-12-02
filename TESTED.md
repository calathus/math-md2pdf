# Verification record — v0.1.1

## Observed for this release

Linux, Python 3.13.5, Pandoc 3.1.11.1, XeTeX (TeX Live 2025/dev/Debian):

- All 19 unit/integration tests passed from source (10.674 s) and from a wheel installed in a fresh virtual environment (10.145 s); no skips. The wheel was built with locally available setuptools and installed without downloading runtime dependencies. An initial direct no-build-isolation installation in the fresh environment could not import setuptools; building the wheel in the environment with setuptools resolved that local tooling issue. Normal pip builds use build isolation and require available build dependencies.
- Tests cover PDF/TeX conversion, AI-export math repair, source/code preservation, strict mode, HTTP endpoints, input limits, metadata removal, old-version rejection and cache-control/frontend markers. CLI reports 0.1.1.
- `bash -n` passed for all shell scripts. The compatibility helper accepted the real Pandoc 3.1.11.1 and rejected a mocked 2.9.2.1. The optional download path was not executed here.
- `systemd-analyze verify` passed using a copy of the unit with the installed executable and working directory substituted with existing local paths. This is a syntax/dependency check, not an actual service launch.
- `check-service.sh` passed against a live local HTTP server, including the PDF signature check, with the systemctl active-state check mocked. The actual install/update scripts have not been run against a real systemd manager.
- JavaScript syntax validation passed. Chromium's environment policy blocked local HTTP navigation; no new interactive browser verification was possible here.

## Previously observed on LXC 100

Ubuntu 22.04.4 LTS, Python 3.10.12, Pandoc 3.14 (private executable inside `.venv`), XeTeX TeX Live 2022/dev: the operator supplied a successful 16-test run in 19.557 seconds for v0.1.0. Pandoc 2.9.2.1 had produced four errors and one failure. The operator subsequently confirmed the drag-and-drop UI worked after reinstalling the package and reported completing the manual systemd setup.

## Remaining target verification

Run the 19 tests and the new service check on LXC 100 after publishing v0.1.1. Actual automated systemd installation/update, service startup and reboot persistence, resource controls, GitHub Actions matrix, native Windows installer, and Docker build/runtime have not been verified here. The Docker base was changed to Debian trixie, whose packaged Pandoc meets the minimum version. No hostile-input sandbox or public-service readiness is claimed.
