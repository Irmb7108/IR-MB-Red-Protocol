#!/usr/bin/env python3

# ============================================================
# IR-MB // RED PROTOCOL
# KDE Plasma Style Builder
# Version 1.0.0
# ============================================================

import argparse
import hashlib
import json
import os
import shutil
import tempfile

from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent

STYLE_ID = "IRMB-Red-Protocol"

METADATA = ROOT / "plasma-style/metadata.json"

COLORS = ROOT / "color-schemes/IRMBFSociety.colors"

OUTPUT = ROOT / "build/desktoptheme" / STYLE_ID

GREEN = "\033[1;32m"
RED = "\033[1;31m"
CYAN = "\033[1;36m"
YELLOW = "\033[1;33m"
RESET = "\033[0m"


def success(message):
    print(f"{GREEN}[OK]{RESET} {message}")


def fail(message):
    raise SystemExit(f"{RED}[FAIL]{RESET} {message}")


def section(message):
    print()
    print(f"{CYAN}━━ {message} ━━{RESET}")
    print()


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def find_breeze():

    candidates = (
        Path("/usr/share/plasma/desktoptheme/default"),
        Path("/usr/local/share/plasma/desktoptheme/default"),
    )

    for candidate in candidates:
        if (candidate / "metadata.json").is_file():
            return candidate

    fail("KDE Breeze Plasma Style was not found.")


def validate():

    if os.geteuid() == 0:
        fail("Do not run this builder as root.")

    for path in (METADATA, COLORS):

        if not path.is_file() or path.is_symlink():
            fail(f"Missing or invalid source: {path}")

    metadata = json.loads(
        METADATA.read_text(encoding="utf-8")
    )

    plugin = metadata["KPlugin"]

    if plugin["Id"] != STYLE_ID:
        fail("Unexpected Plasma Style identifier.")

    if not plugin.get("Authors"):
        fail("Original author attribution is missing.")

    if not plugin.get("License"):
        fail("License information is missing.")

    colors = COLORS.read_text(encoding="utf-8")

    if "ColorScheme=IRMBFSociety" not in colors:
        fail("Unexpected color scheme.")

    success(f"Style ID: {STYLE_ID}")
    success(f"Style version: {plugin['Version']}")
    success(f"License: {plugin['License']}")
    success("Original attribution preserved.")
    success("IRMBFSociety color scheme verified.")


def build(base, replace=False):

    parent = OUTPUT.parent

    for directory in (ROOT / "build", parent):
        if directory.is_symlink():
            fail(f"Unexpected symlink: {directory}")

    if OUTPUT.is_symlink():
        fail("Refusing to replace a symbolic link.")

    if OUTPUT.exists():

        if not OUTPUT.is_dir():
            fail("Output is not a directory.")

        if not replace:
            fail(
                "Output already exists. "
                "Use --rebuild to replace generated files."
            )

    parent.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(
        prefix=".irmb-plasma-",
        dir=parent,
    ) as temporary:

        temporary = Path(temporary)

        stage = temporary / STYLE_ID

        section("BUILDING PLASMA STYLE")

        shutil.copytree(base, stage)

        success("Breeze assets copied.")

        shutil.copy2(
            METADATA,
            stage / "metadata.json",
        )

        success("RED PROTOCOL metadata applied.")

        shutil.copy2(
            COLORS,
            stage / "colors",
        )

        success("FSOCIETY palette applied.")

        section("VERIFYING OUTPUT")

        if digest(stage / "metadata.json") != digest(METADATA):
            fail("Metadata verification failed.")

        if digest(stage / "colors") != digest(COLORS):
            fail("Color verification failed.")

        success("Metadata verified.")
        success("Color scheme verified.")

        files = [
            path for path in stage.rglob("*")
            if path.is_file()
        ]

        if len(files) < 3:
            fail("Unexpectedly small Plasma Style output.")

        old = temporary / "previous"

        if OUTPUT.exists():
            OUTPUT.rename(old)

        try:
            stage.rename(OUTPUT)

        except OSError:

            if old.exists() and not OUTPUT.exists():
                old.rename(OUTPUT)

            raise

    size = sum(
        path.stat().st_size
        for path in OUTPUT.rglob("*")
        if path.is_file()
    )

    section("BUILD REPORT")

    print(f"Style:   {STYLE_ID}")
    print(f"Files:   {len(files)}")
    print(f"Size:    {size / 1024:.1f} KiB")
    print(f"Output:  {OUTPUT}")

    print()

    success("Plasma Style generated successfully.")
    success("Installed Plasma themes were not modified.")


def main():

    parser = argparse.ArgumentParser(
        description="IR-MB Plasma Style Builder"
    )

    parser.add_argument(
        "--rebuild",
        action="store_true",
        help="Replace the previously generated build output.",
    )

    args = parser.parse_args()

    print()
    print(f"{CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    print(" IR-MB // RED PROTOCOL")
    print(" KDE PLASMA STYLE BUILDER")
    print(" V1.0.0")
    print(f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{RESET}")

    section("VALIDATING SOURCE")

    validate()

    base = find_breeze()

    success(f"Breeze source: {base}")

    build(base, replace=args.rebuild)

    print()
    print(f"{CYAN}Hello, friend.{RESET}")


if __name__ == "__main__":

    try:
        main()

    except KeyboardInterrupt:
        fail("Operation cancelled.")

    except (OSError, ValueError, KeyError) as error:
        fail(str(error))
