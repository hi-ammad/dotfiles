#!/usr/bin/env python3
"""Validate repository files without modifying the environment."""

import argparse
import json
import os
import shutil
import subprocess
import tomllib
import xml.etree.ElementTree as ET

from collections import Counter
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]

CHECKERS = {
    ".sh": ("bash", "-n"),
    ".lua": ("luac", "-p"),
    ".js": ("node", "--check"),
}

SHELL_FILES = {
    ".bashrc",
    ".bash_profile",
    ".bash_logout",
    ".profile",
}

PRIVATE_PATHS = (
    "librewolf/profile/chrome/local.css",
    "fastfetch/.config/fastfetch/logos",
    "wallpapers/Pictures/Wallpaper/desktop-wallpaper/moonlight-mountain-4k.png",
    "screenshots",
)


def git_files(*options):
    output = subprocess.check_output(
        ["git", "ls-files", "-z", *options],
        cwd=ROOT,
    )

    return sorted({
        Path(os.fsdecode(item))
        for item in output.split(b"\0")
        if item
    })


class Validator:
    def __init__(self, verbose=False, strict=False):
        self.verbose = verbose
        self.strict = strict
        self.results = Counter()

    def report(self, status, subject, detail=""):
        self.results[status] += 1

        if self.verbose or status in {"FAIL", "WARN"}:
            message = f"[{status}] {subject}"

            if detail:
                message += f" — {detail}"

            print(message)

    def command(self, subject, command):
        if not shutil.which(command[0]):
            self.report(
                "FAIL" if self.strict else "WARN",
                subject,
                f"{command[0]} unavailable",
            )
            return

        try:
            result = subprocess.run(
                command,
                cwd=ROOT,
                capture_output=True,
                text=True,
                timeout=60,
            )

            if result.returncode:
                self.report(
                    "FAIL",
                    subject,
                    result.stderr.strip() or result.stdout.strip(),
                )
            else:
                self.report("PASS", subject)

        except (OSError, subprocess.TimeoutExpired) as error:
            self.report("FAIL", subject, str(error))

    def symlink(self, relative, path):
        target = path.readlink()

        if target.is_absolute():
            self.report("FAIL", relative, "Absolute symlink")
            return

        resolved = path.resolve(strict=True)

        if not resolved.is_relative_to(ROOT):
            self.report("FAIL", relative, "Target escapes repository")
            return

        self.report("PASS", relative, "Relative symlink")

    def file(self, relative):
        path = ROOT / relative

        try:
            if path.is_symlink():
                self.symlink(relative, path)
                return

            if not path.is_file():
                self.report("FAIL", relative, "File missing")
                return

            suffix = path.suffix

            if path.name in SHELL_FILES:
                self.command(relative, ("bash", "-n", str(path)))
                return

            if suffix in CHECKERS:
                self.command(
                    relative,
                    (*CHECKERS[suffix], str(path)),
                )
                return

            if suffix == ".json":
                json.loads(path.read_text(encoding="utf-8"))

            elif suffix == ".toml":
                tomllib.loads(path.read_text(encoding="utf-8"))

            elif suffix == ".py":
                compile(path.read_bytes(), str(relative), "exec")

            elif suffix in {".svg", ".xml"}:
                ET.parse(path)

            else:
                self.report("SKIP", relative, "Unsupported format")
                return

            self.report("PASS", relative)

        except (OSError, ValueError, SyntaxError,
                RuntimeError, ET.ParseError) as error:
            self.report("FAIL", relative, str(error))

    def private_assets(self, files):
        for name in PRIVATE_PATHS:
            private = Path(name)

            exposed = any(
                path == private or private in path.parents
                for path in files
            )

            self.report(
                "FAIL" if exposed else "PASS",
                private,
                "Publication candidate" if exposed
                else "Protected",
            )

    def summary(self):
        print("\n===== VALIDATION SUMMARY =====")

        for status in ("PASS", "FAIL", "WARN", "SKIP"):
            print(f"{status}: {self.results[status]}")

        return int(self.results["FAIL"] > 0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)

    parser.add_argument(
        "--verbose",
        action="store_true",
        help="Show every validation result",
    )

    parser.add_argument(
        "--strict",
        action="store_true",
        help="Fail when a required validator is unavailable",
    )

    args = parser.parse_args()

    validator = Validator(
        verbose=args.verbose,
        strict=args.strict,
    )

    files = git_files(
        "--cached",
        "--others",
        "--exclude-standard",
    )

    print("===== CONFIGURATION VALIDATION =====")

    for path in files:
        validator.file(path)

    print("===== PRIVATE ASSET PROTECTION =====")

    validator.private_assets(files)

    print("===== GIT VALIDATION =====")

    validator.command(
        "Working tree",
        ("git", "diff", "--check"),
    )

    validator.command(
        "Staged changes",
        ("git", "diff", "--cached", "--check"),
    )

    return validator.summary()


if __name__ == "__main__":
    raise SystemExit(main())
