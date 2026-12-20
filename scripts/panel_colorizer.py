#!/usr/bin/env python3

# ============================================================
# IR-MB // RED PROTOCOL
# Panel Colorizer Preset Manager
# Version 2.0.0
# ============================================================

import argparse
import json
import os
import tempfile

from pathlib import Path

from installer import (
    ROOT,
    HOME,
    CYAN,
    RESET,
    success,
    warning,
    fail,
    section,
    copy_verified,
    inventory,
    check_target,
    get_data_home,
)


PLUGIN_ID = "luisbocanegra.panel.colorizer"

SOURCE = ROOT / "panel-colorizer"

PRESETS = (
    "IR-MB Anonymous",
    "IR-MB Blackout Islands",
    "IR-MB Stealth Carbon",
)

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def config_home():

    value = os.environ.get("XDG_CONFIG_HOME")

    if value and Path(value).is_absolute():
        return Path(value)

    return HOME / ".config"


def preset_root():

    return config_home() / "panel-colorizer/presets"


def check_plugin():

    locations = (
        get_data_home() / "plasma/plasmoids" / PLUGIN_ID,
        Path("/usr/share/plasma/plasmoids") / PLUGIN_ID,
        Path("/usr/local/share/plasma/plasmoids") / PLUGIN_ID,
    )

    for location in locations:

        metadata = location / "metadata.json"

        if not metadata.is_file():
            continue

        info = json.loads(
            metadata.read_text(encoding="utf-8")
        )

        version = info["KPlugin"].get("Version", "Unknown")

        success("Panel Colorizer detected.")
        success(f"Version: {version}")

        return True

    warning("Panel Colorizer was not detected.")

    return False


def validate_preset(name):

    directory = SOURCE / name

    if not directory.is_dir() or directory.is_symlink():
        fail(f"Invalid preset directory: {name}")

    expected = {"settings.json", "preview.png"}

    actual = {
        item.name for item in directory.iterdir()
    }

    if actual != expected:
        fail(f"Unexpected preset contents: {name}")

    settings = directory / "settings.json"
    preview = directory / "preview.png"

    for item in (settings, preview):

        if item.is_symlink() or not item.is_file():
            fail(f"Invalid preset file: {item}")

    data = json.loads(
        settings.read_text(encoding="utf-8")
    )

    if not isinstance(data, dict) or not data:
        fail(f"Invalid settings structure: {name}")

    with preview.open("rb") as stream:

        if stream.read(8) != PNG_SIGNATURE:
            fail(f"Invalid PNG signature: {name}")

    success(f"Validated: {name}")


def install(destination, dry_run=False):

    section("VALIDATING PANEL PRESETS")

    for name in PRESETS:
        validate_preset(name)

    section("INSTALLATION PLAN")

    print(f"Destination: {destination}")
    print()

    plan = []

    base = destination.parent.parent

    for name in PRESETS:

        source = SOURCE / name
        target = destination / name

        check_target(target, base)

        if target.exists():

            warning(f"Already installed: {name}")
            continue

        success(f"Available: {name}")

        plan.append((source, target))

    if dry_run:

        print()
        success("Preview completed.")
        print("No files were installed.")

        return len(plan)

    if not plan:

        print()
        warning("No new presets to install.")

        return 0

    destination.mkdir(
        parents=True,
        exist_ok=True,
    )

    section("INSTALLING PRESETS")

    for source, target in plan:

        with tempfile.TemporaryDirectory(
            prefix=".irmb-preset-",
            dir=destination,
        ) as temporary:

            stage = Path(temporary) / target.name

            copy_verified(source, stage)

            check_target(target, base)

            if target.exists() or target.is_symlink():
                fail(f"Target already exists: {target}")

            stage.rename(target)

            success(f"Installed: {target.name}")

    print()
    success("Panel presets installed.")

    print("Existing presets were preserved.")
    print("Your active panel appearance was not changed.")
    print("Select a preset from Panel Colorizer settings.")

    return len(plan)


def test():

    section("ISOLATED PANEL PRESET TEST")

    with tempfile.TemporaryDirectory(
        prefix="irmb-panel-test-"
    ) as temporary:

        destination = (
            Path(temporary)
            / "panel-colorizer"
            / "presets"
        )

        count = install(
            destination,
            dry_run=True,
        )

        if count != len(PRESETS):
            fail("Unexpected installation plan.")

        if destination.exists():
            fail("Preview created unexpected files.")

        count = install(destination)

        if count != len(PRESETS):
            fail("Preset installation failed.")

        section("VERIFYING FILES")

        for name in PRESETS:

            source = SOURCE / name
            target = destination / name

            if inventory(source) != inventory(target):
                fail(f"Preset mismatch: {name}")

            success(f"Identical: {name}")

        section("TESTING OVERWRITE PROTECTION")

        modified = (
            destination
            / PRESETS[0]
            / "settings.json"
        )

        modified.write_text(
            '{"test": true}\n',
            encoding="utf-8",
        )

        before = inventory(modified)

        count = install(destination)

        if count != 0:
            fail("Existing presets were replaced.")

        if inventory(modified) != before:
            fail("Modified preset was overwritten.")

        success("Existing user changes preserved.")

    section("PANEL TEST REPORT")

    success("All three presets validated.")
    success("Installation preview passed.")
    success("Isolated installation passed.")
    success("File integrity verified.")
    success("Overwrite protection passed.")
    success("Temporary files removed.")
    success("Active panel configuration unchanged.")

    print()
    print("Hello, friend.")


def main():

    if os.geteuid() == 0:
        fail("Do not run this script as root.")

    parser = argparse.ArgumentParser(
        description="IR-MB Panel Colorizer Preset Manager"
    )

    parser.add_argument(
        "action",
        choices=(
            "check",
            "preview",
            "install",
            "test",
        ),
    )

    args = parser.parse_args()

    print()
    print(f"{CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    print(" IR-MB // RED PROTOCOL")
    print(" PANEL COLORIZER PRESET MANAGER")
    print(" V2.0.0")
    print(f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{RESET}")

    if args.action == "check":

        check_plugin()

        print()

        for name in PRESETS:
            validate_preset(name)

        print()
        print(f"Target: {preset_root()}")

    elif args.action == "preview":

        check_plugin()

        install(
            preset_root(),
            dry_run=True,
        )

    elif args.action == "install":

        if not check_plugin():
            fail("Install Panel Colorizer first.")

        count = install(
            preset_root(),
            dry_run=True,
        )

        if not count:
            return

        answer = input(
            "Install missing presets? [y/N]: "
        ).strip().lower()

        if answer != "y":
            print("Installation cancelled.")
            return

        install(preset_root())

    elif args.action == "test":

        test()


if __name__ == "__main__":

    try:
        main()

    except (KeyboardInterrupt, EOFError):
        fail("Operation cancelled.")

    except (OSError, ValueError, KeyError) as error:
        fail(str(error))
