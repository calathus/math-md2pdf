"""Minimal HTTP server for trusted LAN use; not an Internet-facing service."""
from __future__ import annotations
import argparse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import logging
import socket
import sys
import threading
from urllib.parse import parse_qs, urlsplit
from . import __version__
from .converter import RESOURCES, MAX_INPUT, ConversionError, Options, convert_text, check_dependencies


class Server(ThreadingHTTPServer):
    daemon_threads = True

    def __init__(self, address, jobs=2, timeout=120):
        super().__init__(address, Handler)
        self.slots = threading.BoundedSemaphore(jobs)
        self.conversion_timeout = timeout


class Handler(BaseHTTPRequestHandler):
    server_version = f"math-md2pdf/{__version__}"

    def setup(self):
        self.request.settimeout(15)
        super().setup()

    def _send(self, code, data, kind, extra=None):
        self.send_response(code)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        self.send_header("Content-Security-Policy", "default-src 'none'; style-src 'self'; script-src 'self'; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'")
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(data)

    def _json(self, code, value):
        self._send(code, json.dumps(value).encode(), "application/json; charset=utf-8")

    def do_GET(self):
        path = urlsplit(self.path).path
        assets = {"/": ("index.html", "text/html; charset=utf-8"),
                  "/style.css": ("style.css", "text/css; charset=utf-8"),
                  "/app.js": ("app.js", "application/javascript; charset=utf-8")}
        if path in assets:
            name, kind = assets[path]
            self._send(200, (RESOURCES / name).read_bytes(), kind)
        elif path == "/api/health":
            try:
                check_dependencies()
            except ConversionError as exc:
                return self._json(503, {"status": "unavailable", "error": str(exc)})
            self._json(200, {"status": "ok", "version": __version__})
        else:
            self._json(404, {"error": "Not found"})

    def do_POST(self):
        url = urlsplit(self.path)
        if url.path not in {"/api/convert", "/api/latex"}:
            return self._json(404, {"error": "Not found"})
        # A non-simple content type and custom header prevent cross-origin HTML form submissions.
        # There is deliberately no CORS support or authentication in this trusted-LAN app.
        if self.headers.get_content_type() != "text/markdown" or self.headers.get("X-Math-Md2pdf") != "1":
            return self._json(415, {"error": "Send UTF-8 text/markdown and X-Math-Md2pdf: 1"})
        if self.headers.get("Transfer-Encoding"):
            return self._json(400, {"error": "Chunked uploads are not supported"})
        try:
            size = int(self.headers.get("Content-Length", "-1"))
            if not 0 < size <= MAX_INPUT:
                return self._json(413, {"error": "Input must be between 1 byte and 1 MiB"})
            params = parse_qs(url.query, keep_blank_values=True, max_num_fields=12)
            allowed = {"paper", "font", "margin", "normalize", "toc", "number_sections"}
            if not set(params) <= allowed or any(len(v) != 1 for v in params.values()):
                raise ValueError("Unknown or duplicate query option")
            def get(key, default):
                return params.get(key, [default])[0]
            def flag(key, default):
                val = get(key, default)
                if val not in {"0", "1"}:
                    raise ValueError(f"{key} must be 0 or 1")
                return val == "1"
            opts = Options(format="tex" if url.path == "/api/latex" else "pdf",
                           paper=get("paper", "letter"), font=get("font", "11pt"),
                           margin=get("margin", "1in"), normalize=flag("normalize", "1"),
                           toc=flag("toc", "0"), number_sections=flag("number_sections", "0"),
                           timeout=self.server.conversion_timeout)
        except ValueError as exc:
            return self._json(400, {"error": str(exc)})
        if not self.server.slots.acquire(blocking=False):
            return self._json(503, {"error": "Converter busy; retry later"})
        try:
            try:
                raw = self.rfile.read(size)
                if len(raw) != size:
                    raise ValueError("Incomplete request body")
                text = raw.decode("utf-8")
                data, log = convert_text(text, opts)
            except (ValueError, UnicodeError) as exc:
                return self._json(400, {"error": str(exc)})
            except (socket.timeout, TimeoutError):
                return self._json(408, {"error": "Upload timed out"})
            except ConversionError as exc:
                return self._json(422, {"error": str(exc)})
            except OSError:
                logging.exception("Conversion I/O failed")
                return self._json(500, {"error": "Server I/O error"})
            kind = "application/pdf" if opts.format == "pdf" else "application/x-tex; charset=utf-8"
            headers = {"Content-Disposition": f'attachment; filename="document.{opts.format}"'}
            if log.strip():
                headers["X-Conversion-Warnings"] = "1"
                logging.warning("Pandoc emitted diagnostics: %s", log[-4000:])
            self._send(200, data, kind, headers)
        finally:
            self.server.slots.release()


def main(argv=None):
    parser = argparse.ArgumentParser(description="Trusted LAN mathematical Markdown conversion server")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", default=8080, type=int)
    parser.add_argument("--jobs", default=2, type=int, choices=range(1, 9))
    parser.add_argument("--timeout", default=120, type=int, choices=range(1, 601), metavar="SECONDS")
    args = parser.parse_args(argv)
    try:
        check_dependencies()
    except ConversionError as exc:
        print(f"Cannot start server: {exc}", file=sys.stderr)
        return 1
    with Server((args.host, args.port), args.jobs, args.timeout) as server:
        print(f"Listening on http://{args.host}:{server.server_port} (trusted users only)", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
