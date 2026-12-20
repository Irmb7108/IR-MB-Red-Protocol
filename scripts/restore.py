#!/usr/bin/env python3

# ============================================================
# IR-MB // RED PROTOCOL
# Theme Recovery Manager
# Version 2.0.0
# ============================================================

import argparse
import os
import tempfile
import shutil

from pathlib import Path

from installer import (
    components,
    get_data_home,
    get_state_home,
    backup_components,
    copy_verified,
    validate_source,
    check_target,
    inventory,
    success,
    warning,
    fail,
    section,
    CYAN,
    RESET,
    install,
)


def backup_root(state_home):

    return (
        state_home
        / "irmb-red-protocol"
        / "backups"
    )


def available_backups(state_home):

    root = backup_root(state_home)

    if not root.exists():
        return []

    if root.is_symlink() or not root.is_dir():
        fail("Invalid backup directory.")

    return sorted(
        (
            path for path in root.iterdir()
            if path.is_dir()
            and not path.is_symlink()
        ),
        reverse=True,
    )


def show_backups(state_home):

    section("AVAILABLE BACKUPS")

    backups = available_backups(state_home)

    if not backups:
        warning("No backups found.")
        return []

    for index, path in enumerate(backups, start=1):

        size = sum(
            item.stat().st_size
            for item in path.rglob("*")
            if item.is_file()
            and not item.is_symlink()
        )

        print(
            f" [{index}] {path.name}"
            f"  ({size / 1024:.1f} KiB)"
        )

    print()

    return backups


def restore(backup, data_home, dry_run=False):

    section("RESTORE PLAN")

    plan = []

    if backup.is_symlink():
        fail("Unexpected backup symlink.")

    if not backup.is_dir():
        fail("Backup directory not found.")

    for item in backup.rglob("*"):

        if item.is_symlink():
            fail(f"Unexpected symlink in backup: {item}")

    for name, pair in components(data_home).items():

        _, target = pair

        source = backup / target.relative_to(data_home)

        check_target(target, data_home)

        print(f"Component: {name}")
        print(f"Target:    {target}")

        if not source.exists():

            warning("Component not present in backup.")
            print()
            continue

        validate_source(source)

        if name == "colors" and not source.is_file():
            fail("Invalid color scheme backup.")

        if name in ("global", "style"):

            if not source.is_dir():
                fail(f"Invalid backup directory: {name}")

            if not (source / "metadata.json").is_file():
                fail(f"Missing metadata: {name}")

        if target.exists():

            warning("Already exists — will not overwrite.")
            print()
            continue

        success("Available for recovery.")

        plan.append((source, target))

        print()

    if dry_run:

        success("Restore preview completed.")
        print("No files were restored.")

        return len(plan)

    if not plan:

        warning("No missing components to restore.")
        return 0

    section("RESTORING FILES")

    for source, target in plan:

        target.parent.mkdir(
            parents=True,
            exist_ok=True,
        )

        with tempfile.TemporaryDirectory(
            prefix=".irmb-restore-",
            dir=target.parent,
        ) as temporary:

            stage = Path(temporary) / target.name

            copy_verified(source, stage)

            check_target(target, data_home)

            if target.exists() or target.is_symlink():
                fail(f"Target already exists: {target}")

            stage.rename(target)

            if inventory(source) != inventory(target):
                fail(f"Restore verification failed: {target}")

            success(f"Restored: {target.name}")

    print()

    success("Recovery completed.")
    success("Restored file contents verified.")

    print("Active desktop settings were not changed.")

    return len(plan)


def interactive_restore():

    data_home = get_data_home()
    state_home = get_state_home()

    backups = show_backups(state_home)

    if not backups:
        return

    answer = input("Select backup number [0 to exit]: ").strip()

    if not answer or answer == "0":
        print("Recovery cancelled.")
        return

    if not answer.isdigit():
        fail("Invalid selection.")

    index = int(answer) - 1

    if not 0 <= index < len(backups):
        fail("Backup number out of range.")

    backup = backups[index]

    print()
    print(f"Selected: {backup.name}")

    count = restore(
        backup,
        data_home,
        dry_run=True,
    )

    if not count:
        warning("Nothing to restore.")
        return

    answer = input(
        "Restore missing components? [y/N]: "
    ).strip().lower()

    if answer != "y":

        print("Recovery cancelled.")
        return

    restore(backup, data_home)


def test_restore():

    section("ISOLATED RECOVERY TEST")

    with tempfile.TemporaryDirectory(
        prefix="irmb-recovery-test-"
    ) as temporary:

        sandbox = Path(temporary)

        source_home = sandbox / "original"
        restored_home = sandbox / "restored"
        state_home = sandbox / "state"

        install("all", source_home)

        backup_components(source_home, state_home)

        backups = available_backups(state_home)

        if len(backups) != 1:
            fail("Test backup creation failed.")

        backup = backups[0]

        section("TESTING RESTORE PREVIEW")

        count = restore(
            backup,
            restored_home,
            dry_run=True,
        )

        if count != 3:
            fail("Unexpected recovery plan.")

        if restored_home.exists():
            fail("Dry run unexpectedly changed the filesystem.")

        section("TESTING RECOVERY")

        count = restore(backup, restored_home)

        if count != 3:
            fail("Not all components were restored.")

        original_components = components(source_home)
        restored_components = components(restored_home)

        for name in original_components:

            original = original_components[name][1]
            recovered = restored_components[name][1]

            if inventory(original) != inventory(recovered):
                fail(f"Recovery mismatch: {name}")

            success(f"{name}: identical")

        section("TESTING OVERWRITE PROTECTION")

        color_file = restored_components["colors"][1]

        color_file.write_text(
            "IR-MB TEST FILE\n",
            encoding="utf-8",
        )

        before = inventory(color_file)

        count = restore(backup, restored_home)

        if count != 0:
            fail("Existing files were unexpectedly replaced.")

        if inventory(color_file) != before:
            fail("Overwrite protection failed.")

        success("Existing modified files were preserved.")

    section("RECOVERY TEST REPORT")

    success("Backup discovery passed.")
    success("Recovery preview passed.")
    success("Recovery integrity passed.")
    success("Overwrite protection passed.")
    success("Temporary files cleaned.")
    success("Installed desktop theme was not modified.")

    print()
    print("Hello, friend.")


def main():

    if os.geteuid() == 0:
        fail("Do not run this script as root.")

    parser = argparse.ArgumentParser(
        description="IR-MB Theme Recovery Manager"
    )

    parser.add_argument(
        "action",
        choices=("list", "restore", "test"),
    )

    args = parser.parse_args()

    print()
    print(f"{CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    print(" IR-MB // RED PROTOCOL")
    print(" THEME RECOVERY MANAGER")
    print(" V2.0.0")
    print(f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{RESET}")

    if args.action == "list":
        show_backups(get_state_home())

    elif args.action == "restore":
        interactive_restore()

    elif args.action == "test":
        test_restore()


if __name__ == "__main__":

    try:
        main()

    except (KeyboardInterrupt, EOFError):
        fail("Operation cancelled.")

    except (OSError, ValueError) as error:
        fail(str(error))
