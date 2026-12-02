import shutil
import threading
import unittest
from unittest.mock import patch
from math_md2pdf.converter import ConversionError
from urllib.request import Request, urlopen
from urllib.error import HTTPError
from math_md2pdf.web import Server


class WebTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = Server(("127.0.0.1", 0))
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()
        cls.base = f"http://127.0.0.1:{cls.server.server_port}"

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.thread.join()

    def post(self, path, data=b"$x^2$", headers=None):
        if headers is None:
            headers = {"Content-Type": "text/markdown", "X-Math-Md2pdf": "1"}
        return urlopen(Request(self.base + path, data=data, headers=headers), timeout=150)

    def test_index_assets(self):
        for path in ("/", "/app.js", "/style.css"):
            with urlopen(self.base + path, timeout=5) as response:
                self.assertEqual(response.status, 200)
                self.assertEqual(response.headers["Cache-Control"], "no-store")
                body = response.read()
                self.assertTrue(body)
                if path == "/":
                    self.assertIn(b"drop-zone", body)
                elif path == "/app.js":
                    self.assertIn(b"dragover", body)

    def test_health(self):
        if not (shutil.which("pandoc") and shutil.which("xelatex")):
            self.skipTest("External dependencies unavailable")
        with urlopen(self.base + "/api/health", timeout=5) as response:
            self.assertIn(b'"ok"', response.read())

    def test_health_incompatible_pandoc(self):
        with patch("math_md2pdf.web.check_dependencies", side_effect=ConversionError("Unsupported Pandoc")):
            with self.assertRaises(HTTPError) as error:
                urlopen(self.base + "/api/health", timeout=5)
            self.assertEqual(error.exception.code, 503)
            self.assertIn(b"Unsupported Pandoc", error.exception.read())

    def test_requires_header(self):
        with self.assertRaises(HTTPError) as error:
            self.post("/api/latex", headers={"Content-Type": "text/markdown"})
        self.assertEqual(error.exception.code, 415)

    def test_invalid_options(self):
        with self.assertRaises(HTTPError) as error:
            self.post("/api/latex?paper=invalid")
        self.assertEqual(error.exception.code, 400)

    def test_size_limit(self):
        with self.assertRaises(HTTPError) as error:
            self.post("/api/latex", data=b"")
        self.assertEqual(error.exception.code, 413)

    @unittest.skipUnless(shutil.which("pandoc"), "Pandoc required")
    def test_latex(self):
        with self.post("/api/latex", b"\\\\[ f\\*g \\\\]") as response:
            self.assertIn(b"f*g", response.read())

    @unittest.skipUnless(shutil.which("pandoc") and shutil.which("xelatex"), "TeX Live required")
    def test_pdf(self):
        with self.post("/api/convert?paper=a4") as response:
            self.assertEqual(response.headers["Content-Type"], "application/pdf")
            self.assertTrue(response.read().startswith(b"%PDF-"))
