import shutil
import subprocess
from unittest.mock import patch
import tempfile
import unittest
from pathlib import Path
from math_md2pdf.converter import ConversionError, Options, convert_file, convert_text, check_dependencies

EXAMPLE = Path(__file__).resolve().parents[1] / "examples" / "math-test.md"


class OptionTests(unittest.TestCase):
    def test_bad_options(self):
        for kw in ({"format": "html"}, {"paper": "bad"}, {"font": "9pt"}, {"margin": "0"}, {"timeout": 0}):
            with self.subTest(kw=kw), self.assertRaises(ValueError):
                Options(**kw)

    def test_old_pandoc_rejected(self):
        with patch("math_md2pdf.converter.Path.is_file", return_value=False), \
             patch("math_md2pdf.converter.shutil.which", return_value="/fake/pandoc"), \
             patch("math_md2pdf.converter.subprocess.run", return_value=subprocess.CompletedProcess([], 0, "pandoc 2.9.2.1\n", "")):
            with self.assertRaisesRegex(ConversionError, "unsupported"):
                check_dependencies()

    def test_supported_pandoc(self):
        for version in ("3.1.11.1", "3.14"):
            with self.subTest(version=version), \
                 patch("math_md2pdf.converter.Path.is_file", return_value=False), \
                 patch("math_md2pdf.converter.shutil.which", return_value="/fake/pandoc"), \
                 patch("math_md2pdf.converter.subprocess.run", return_value=subprocess.CompletedProcess([], 0, f"pandoc {version}\n", "")):
                self.assertEqual(check_dependencies(), "/fake/pandoc")

    def test_empty_and_large_web_input(self):
        for text in (" ", "x" * (1024 * 1024 + 1)):
            with self.assertRaises(ValueError):
                convert_text(text)


@unittest.skipUnless(shutil.which("pandoc"), "Pandoc required")
class TexTests(unittest.TestCase):
    def test_normalization_and_code_preservation(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "with spaces.tex"
            before = EXAMPLE.read_bytes()
            convert_file(EXAMPLE, out, Options(format="tex"))
            tex = out.read_text(encoding="utf-8")
            for expected in (r"\sum_{n=1}^{\infty}", r"\mathcal D[f](s)", "1<p_1", "f*g", r"\textbackslash{}sum\textbackslash{}\_ and f\textbackslash{}*g"):
                self.assertIn(expected, tex)
            self.assertEqual(EXAMPLE.read_bytes(), before)

    def test_strict_preserves_literal_math_escape(self):
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp) / "sample.md"
            source.write_text(r"$f\_g$", encoding="utf-8")
            out = source.with_suffix(".tex")
            convert_file(source, out, Options(format="tex", normalize=False))
            self.assertIn(r"f\_g", out.read_text(encoding="utf-8"))

    def test_web_disallows_images(self):
        with self.assertRaises(ConversionError):
            convert_text("![image](https://example.org/test.png)", Options(format="tex"))

    def test_web_discards_metadata(self):
        result, _ = convert_text("---\ntitle: SENTINEL_TITLE\n---\n\n# Body", Options(format="tex"))
        self.assertNotIn(b"SENTINEL_TITLE", result)


@unittest.skipUnless(shutil.which("pandoc") and shutil.which("xelatex"), "TeX Live required")
class PDFTests(unittest.TestCase):
    def test_regression_pdf(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "example with spaces.pdf"
            log = convert_file(EXAMPLE, out)
            self.assertTrue(out.read_bytes().startswith(b"%PDF-"))
            self.assertNotIn("Missing character", log)
            self.assertNotIn("Bad math environment", log)

    def test_failed_conversion_keeps_output(self):
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp) / "bad.md"
            source.write_text(r"$\invalidcommandxyz$", encoding="utf-8")
            out = source.with_suffix(".pdf")
            out.write_bytes(b"previous output")
            with self.assertRaises(ConversionError):
                convert_file(source, out)
            self.assertEqual(out.read_bytes(), b"previous output")

    def test_web_pdf(self):
        data, log = convert_text(EXAMPLE.read_text(encoding="utf-8"))
        self.assertTrue(data.startswith(b"%PDF-"))
        self.assertEqual(log.strip(), "")
