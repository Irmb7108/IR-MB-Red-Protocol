#!/usr/bin/env python3

# ============================================================
# IR-MB // RED PROTOCOL
# Desktop Collection Installer Engine
# Version 2.0.0
# ============================================================

import argparse
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile

from datetime import datetime
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent

HOME = Path.home()

VERSION = "2.0.0"

GLOBAL_ID = "org.irmb.redprotocol"
STYLE_ID = "IRMB-Red-Protocol"
COLOR_NAME = "IRMBFSociety.colors"

CYAN = "\033[1;36m"
RED = "\033[1;31m"
GREEN = "\033[1;32m"
YELLOW = "\033[1;33m"
RESET = "\033[0m"


def success(message):
    print(f"{GREEN}[OK]{RESET} {message}")


def warning(message):
    print(f"{YELLOW}[WARN]{RESET} {message}")


def fail(message):
    raise SystemExit(f"{RED}[FAIL]{RESET} {message}")


def section(message):
    print()
    print(f"{CYAN}━━ {message} ━━{RESET}")
    print()


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def get_config_home():

    value = os.environ.get("XDG_CONFIG_HOME")

    if value and Path(value).is_absolute():
        return Path(value)

    return HOME / ".config"


def get_data_home():

    value = os.environ.get("XDG_DATA_HOME")

    if value and Path(value).is_absolute():
        return Path(value)

    return HOME / ".local/share"


def get_state_home():

    value = os.environ.get("XDG_STATE_HOME")

    if value and Path(value).is_absolute():
        return Path(value)

    return HOME / ".local/state"


def panel_presets(config_home):

    source_root = ROOT / "panel-colorizer"
    target_root = config_home / "panel-colorizer/presets"

    if not source_root.is_dir() or source_root.is_symlink():
        return []

    return [
        (preset, target_root / preset.name)
        for preset in sorted(source_root.iterdir())
        if preset.is_dir() and not preset.is_symlink()
    ]


def components(data_home):

    return {
        "colors": (
            ROOT / "color-schemes" / COLOR_NAME,
            data_home / "color-schemes" / COLOR_NAME,
        ),

        "style": (
            ROOT / "build/desktoptheme" / STYLE_ID,
            data_home / "plasma/desktoptheme" / STYLE_ID,
        ),

        "global": (
            ROOT / "look-and-feel" / GLOBAL_ID,
            data_home / "plasma/look-and-feel" / GLOBAL_ID,
        ),
    }


def check_dependencies():

    section("SYSTEM INFORMATION")

    print(f"Python: {sys.version.split()[0]}")
    print(f"Config directory: {get_config_home()}")
    print(f"Data directory:   {get_data_home()}")

    section("SYSTEM TOOLS")

    for name in (
        "python3",
        "plasmashell",
        "kpackagetool6",
        "plasma-apply-lookandfeel",
        "plasma-apply-colorscheme",
    ):

        result = shutil.which(name)

        if result:
            success(f"{name}: {result}")
        else:
            warning(f"{name} not found in PATH")

    section("BREEZE")

    breeze = (
        Path("/usr/share/plasma/desktoptheme/default"),
        Path("/usr/local/share/plasma/desktoptheme/default"),
    )

    if any((p / "metadata.json").is_file() for p in breeze):
        success("Breeze Plasma Style detected.")
    else:
        warning("Breeze Plasma Style not found.")

    section("APPEARANCE DEPENDENCIES")

    icon_paths = (
        get_data_home() / "icons/la-capitaine-icon-theme",
        Path("/usr/share/icons/la-capitaine-icon-theme"),
        HOME / ".icons/la-capitaine-icon-theme",
    )

    if any((p / "index.theme").is_file() for p in icon_paths):
        success("La Capitaine icon theme detected.")
    else:
        warning("La Capitaine icon theme not detected.")

    darkly_paths = (
        Path("/usr/lib/qt6/plugins/styles"),
        Path("/usr/lib64/qt6/plugins/styles"),
        Path("/usr/local/lib/qt6/plugins/styles"),
    )

    if any(
        list(path.glob("*darkly*.so"))
        for path in darkly_paths
        if path.is_dir()
    ):
        success("Darkly style plugin detected.")
    else:
        warning("Darkly not detected in common plugin paths.")

    section("OPTIONAL COMPONENTS")

    panel = (
        get_data_home()
        / "plasma/plasmoids/luisbocanegra.panel.colorizer"
    )

    system_panel = Path(
        "/usr/share/plasma/plasmoids/"
        "luisbocanegra.panel.colorizer"
    )

    if panel.is_dir() or system_panel.is_dir():
        success("Panel Colorizer detected.")
    else:
        warning("Panel Colorizer not detected.")

    if shutil.which("sddm"):
        success("SDDM executable detected.")
    else:
        warning("SDDM not detected.")

    print()
    print("Dependency detection is advisory.")
    print("No packages were installed.")


def build_style(rebuild=False):

    builder = ROOT / "scripts/build_plasma.py"

    if not builder.is_file():
        fail("Plasma Style Builder not found.")

    args = [
        sys.executable,
        str(builder),
    ]

    if rebuild:
        args.append("--rebuild")

    subprocess.run(
        args,
        cwd=ROOT,
        check=True,
    )


def validate_source(path):

    if not path.exists() or path.is_symlink():
        fail(f"Missing or invalid source: {path}")

    if path.is_dir():

        for item in path.rglob("*"):

            if item.is_symlink():
                fail(f"Unexpected source symlink: {item}")

            if not item.is_dir() and not item.is_file():
                fail(f"Unexpected source file type: {item}")

    elif not path.is_file():
        fail(f"Unexpected source type: {path}")


def inventory(path):

    if path.is_file():
        return {".": digest(path)}

    return {
        str(item.relative_to(path)): digest(item)
        for item in path.rglob("*")
        if item.is_file()
    }


def copy_verified(source, target):

    validate_source(source)

    if target.exists() or target.is_symlink():
        fail(f"Destination already exists: {target}")

    target.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    if source.is_dir():
        shutil.copytree(source, target)
    else:
        shutil.copy2(source, target)

    if inventory(source) != inventory(target):
        fail(f"Copy verification failed: {target}")

    success(f"Verified: {target.name}")


def check_target(target, root_dir):

    base = root_dir.resolve()

    if target.is_symlink():
        fail(f"Unexpected target symlink: {target}")

    if not target.parent.resolve().is_relative_to(base):
        fail(f"Target outside allowed directory: {target}")

    current = target.parent

    while current != root_dir:

        if current.is_symlink():
            fail(f"Unexpected directory symlink: {current}")

        if current.parent == current:
            fail("Invalid installation path.")

        current = current.parent


def backup_components(data_home, state_home):

    section("BACKUP")

    stamp = datetime.now().strftime(
        "%Y%m%d-%H%M%S-%f"
    )

    backup = (
        state_home
        / "irmb-red-protocol"
        / "backups"
        / stamp
    )

    found = False

    for name, pair in components(data_home).items():

        _, target = pair

        check_target(target, data_home)

        if not target.exists():
            continue

        destination = backup / target.relative_to(data_home)

        copy_verified(target, destination)

        found = True

    if found:
        success(f"Backup created: {backup}")
    else:
        warning("No installed theme components found.")

    print()
    print("Only IR-MB theme files are backed up.")
    print("Desktop configuration files are not changed.")


def install(selected, data_home, dry_run=False, config_home=None):

    if config_home is None:
        config_home = get_config_home()

    available = components(data_home)

    names = (
        ("colors", "style", "global", "presets")
        if selected == "all"
        else (selected,)
    )

    section("INSTALLATION PLAN")

    plan = []

    for name in names:

        if name == "presets":

            presets = panel_presets(config_home)

            if not presets:
                warning("No Panel Colorizer presets found.")
                continue

            for source, target in presets:

                check_target(target, config_home)
                validate_source(source)

                print(f"Component: preset ({source.name})")
                print(f"Source:    {source}")
                print(f"Target:    {target}")

                if target.exists():
                    warning("Already installed — will not overwrite.")
                else:
                    success("Available for installation.")
                    plan.append((source, target, config_home))

                print()

            continue

        source, target = available[name]

        check_target(target, data_home)

        if name == "style" and not source.exists():

            if dry_run:
                warning("Plasma Style must be built first.")
            else:
                build_style()

        if source.exists():
            validate_source(source)

        elif not dry_run or name != "style":
            fail(f"Missing source: {source}")

        print(f"Component: {name}")
        print(f"Source:    {source}")
        print(f"Target:    {target}")

        if target.exists():
            warning("Already installed — will not overwrite.")
        else:
            success("Available for installation.")
            plan.append((source, target, data_home))

        print()

    if dry_run:
        success("Dry run completed. No files installed.")
        return

    if not plan:
        warning("No new components to install.")
        return

    section("INSTALLING")

    for source, target, allowed_root in plan:

        target.parent.mkdir(
            parents=True,
            exist_ok=True,
        )

        with tempfile.TemporaryDirectory(
            prefix=".irmb-stage-",
            dir=target.parent,
        ) as temporary:

            staged = Path(temporary) / target.name

            copy_verified(source, staged)

            check_target(target, allowed_root)

            if target.exists() or target.is_symlink():
                fail(f"Target appeared during installation: {target}")

            staged.rename(target)

            success(f"Installed: {target}")

    section("COMPLETE")

    print("Theme files installed.")
    print("Existing installations were not overwritten.")
    print("Your desktop layout was not changed.")
    print("Your active theme was not changed.")
    print()
    print("Open KDE System Settings to apply the theme.")
    print()
    print("Hello, friend.")


def test_installation():

    section("ISOLATED INSTALLATION TEST")

    with tempfile.TemporaryDirectory(
        prefix="irmb-theme-test-"
    ) as temporary:

        sandbox = Path(temporary)

        config_home = sandbox / "config"
        data_home = sandbox / "share"
        state_home = sandbox / "state"

        install("all", data_home, config_home=config_home)

        section("VERIFYING TEST INSTALLATION")

        for name, pair in components(data_home).items():

            source, target = pair

            if not target.exists():
                fail(f"Missing test component: {name}")

            if inventory(source) != inventory(target):
                fail(f"Test verification failed: {name}")

            success(f"{name}: identical")

        for source, target in panel_presets(config_home):

            if not target.exists():
                fail(f"Missing test preset: {source.name}")

            if inventory(source) != inventory(target):
                fail(f"Test preset verification failed: {source.name}")

            success(f"preset ({source.name}): identical")

        backup_components(data_home, state_home)

        section("TESTING EXISTING INSTALLATION PROTECTION")

        install("all", data_home, config_home=config_home)

        for name, pair in components(data_home).items():

            source, target = pair

            if inventory(source) != inventory(target):
                fail(f"Existing component changed: {name}")

        for source, target in panel_presets(config_home):

            if inventory(source) != inventory(target):
                fail(f"Existing preset changed: {source.name}")

        success("Existing installation protection verified.")

    section("TEST REPORT")

    success("Isolated installation passed.")
    success("File integrity verified.")
    success("Backup test passed.")
    success("Temporary test directory cleaned.")
    success("Installed desktop theme was not modified.")

    print()
    print("Hello, friend.")


def main():

    if os.geteuid() == 0:
        fail("Do not run the user installer as root.")

    parser = argparse.ArgumentParser(
        description="IR-MB Red Protocol Installer"
    )

    parser.add_argument(
        "action",
        choices=(
            "check",
            "build",
            "test",
            "backup",
            "install",
        ),
    )

    parser.add_argument(
        "--component",
        choices=(
            "all",
            "colors",
            "style",
            "global",
            "presets",
        ),
        default="all",
    )

    parser.add_argument(
        "--dry-run",
        action="store_true",
    )

    args = parser.parse_args()

    print()
    print(f"{CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    print(" IR-MB // RED PROTOCOL")
    print(" KDE PLASMA 6 DESKTOP COLLECTION")
    print(f" V{VERSION}")
    print(f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{RESET}")

    if args.action == "check":
        check_dependencies()

    elif args.action == "build":
        build_style(rebuild=True)

    elif args.action == "test":
        test_installation()

    elif args.action == "backup":
        backup_components(
            get_data_home(),
            get_state_home(),
        )

    elif args.action == "install":
        install(
            args.component,
            get_data_home(),
            dry_run=args.dry_run,
            config_home=get_config_home(),
        )


if __name__ == "__main__":

    try:
        main()

    except KeyboardInterrupt:
        fail("Operation cancelled.")

    except (
        OSError,
        ValueError,
        subprocess.CalledProcessError,
    ) as error:
        fail(str(error))
