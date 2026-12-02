# HTTP API (v0.1)

Base URL defaults to `http://127.0.0.1:8080`. Trusted LAN only; no authentication, CORS or TLS. Browser UI uses the same API as CLI callers.

| Method | Path | Response |
|---|---|---|
| GET | `/` | Web interface |
| GET | `/api/health` | JSON application version and dependency compatibility (503 on missing/old Pandoc; does not compile a document) |
| POST | `/api/convert` | PDF attachment |
| POST | `/api/latex` | Standalone LaTeX attachment |

POST body: UTF-8 Markdown, 1 byte to 1 MiB. Required headers: `Content-Type: text/markdown; charset=utf-8` and `X-Math-Md2pdf: 1`. No multipart or chunked requests.

| Query parameter | Allowed values | Default |
|---|---|---|
| paper | letter, a4 | letter |
| font | 10pt, 11pt, 12pt | 11pt |
| margin | 0.75in, 1in, 1.25in | 1in |
| normalize | 0, 1 | 1 |
| toc | 0, 1 | 0 |
| number_sections | 0, 1 | 0 |

Unknown or duplicate options are rejected. Status 200 returns the document; `X-Conversion-Warnings: 1` indicates compiler diagnostics, which are logged. Error bodies are JSON with an `error` string. Typical statuses: 400 bad options/body, 408 timed-out upload, 413 invalid size, 415 missing request headers, 422 failed compilation, 500 server I/O failure, 503 busy or missing health dependencies. `--jobs` and `--timeout` are server settings, not user-controlled query parameters.

```bash
curl --fail -H 'Content-Type: text/markdown' -H 'X-Math-Md2pdf: 1' \
    --data-binary @notes.md 'http://127.0.0.1:8080/api/latex?normalize=0' \
    -o notes.tex
```
