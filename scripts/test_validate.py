"""Regression tests for repository validation."""

import tempfile
import unittest

from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from unittest.mock import patch

import validate


class ValidatorTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)

        self.root = Path(directory.name)

        root_patch = patch.object(validate, "ROOT", self.root)
        root_patch.start()
        self.addCleanup(root_patch.stop)

        output = redirect_stdout(StringIO())
        output.__enter__()
        self.addCleanup(output.__exit__, None, None, None)

        self.validator = validate.Validator(strict=True)

    def write(self, name, content):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
        return path

    def check(self, name, expected):
        self.validator.file(Path(name))
        self.assertEqual(self.validator.results[expected], 1)

    def test_valid_json(self):
        self.write("config.json", '{"enabled": true}')
        self.check("config.json", "PASS")

    def test_invalid_json(self):
        self.write("config.json", '{"enabled": }')
        self.check("config.json", "FAIL")

    def test_valid_toml(self):
        self.write("config.toml", "[theme]\nname = 'native'")
        self.check("config.toml", "PASS")

    def test_invalid_toml(self):
        self.write("config.toml", "name =")
        self.check("config.toml", "FAIL")

    def test_valid_python(self):
        self.write("script.py", "print('hello')\n")
        self.check("script.py", "PASS")

    def test_invalid_python(self):
        self.write("script.py", "def broken(\n")
        self.check("script.py", "FAIL")

    def test_valid_xml(self):
        self.write("icon.svg", "<svg></svg>")
        self.check("icon.svg", "PASS")

    def test_invalid_xml(self):
        self.write("icon.svg", "<svg>")
        self.check("icon.svg", "FAIL")

    def test_relative_symlink(self):
        self.write("target.txt", "content")
        (self.root / "link").symlink_to("target.txt")
        self.check("link", "PASS")

    def test_broken_symlink(self):
        (self.root / "link").symlink_to("missing")
        self.check("link", "FAIL")

    def test_absolute_symlink(self):
        target = self.write("target.txt", "content")
        (self.root / "link").symlink_to(target)
        self.check("link", "FAIL")

    def test_external_symlink(self):
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory) / "external.txt"
            target.write_text("content")

            relative = validate.os.path.relpath(
                target, self.root
            )

            (self.root / "link").symlink_to(relative)
            self.check("link", "FAIL")

    def test_circular_symlink(self):
        (self.root / "link").symlink_to("link")
        self.check("link", "FAIL")

    def test_missing_file(self):
        self.check("missing.json", "FAIL")

    def test_unsupported_format(self):
        self.write("README.md", "# Documentation")
        self.check("README.md", "SKIP")

    def test_private_asset_exposure(self):
        files = [
            Path("librewolf/profile/chrome/local.css"),
            Path("screenshots/example.png"),
        ]

        self.validator.private_assets(files)
        self.assertEqual(self.validator.results["FAIL"], 2)

    def test_private_assets_protected(self):
        self.validator.private_assets([])
        self.assertEqual(
            self.validator.results["PASS"],
            len(validate.PRIVATE_PATHS),
        )

    def test_missing_required_tool(self):
        with patch.object(
            validate.shutil, "which", return_value=None
        ):
            self.validator.command("test", ("missing-tool",))

        self.assertEqual(self.validator.results["FAIL"], 1)

    def test_missing_optional_tool(self):
        validator = validate.Validator(strict=False)

        with patch.object(
            validate.shutil, "which", return_value=None
        ):
            validator.command("test", ("missing-tool",))

        self.assertEqual(validator.results["WARN"], 1)

    def test_success_exit_code(self):
        self.assertEqual(self.validator.summary(), 0)

    def test_failure_exit_code(self):
        self.validator.report("FAIL", "example")
        self.assertEqual(self.validator.summary(), 1)


if __name__ == "__main__":
    unittest.main()
