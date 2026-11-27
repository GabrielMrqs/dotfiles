#!/usr/bin/env python3
"""Install only audited files, with backups and guarded restoration."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import shutil
import tempfile

ROOT = Path(__file__).resolve().parent


def exists(path):
    return path.exists() or path.is_symlink()


def identity(path):
    if path.is_symlink():
        return {"link": os.readlink(path)}
    if path.is_file():
        return {"sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
    return None


def check_parents(path, target):
    parent = path.parent
    while parent != target:
        if parent.is_symlink() or (parent.exists() and not parent.is_dir()):
            raise SystemExit(f"Unsafe parent; inspect manually: {parent}")
        parent = parent.parent


def restore(directory, target, dry_run):
    directory = directory.resolve()
    manifest = json.loads((directory / "manifest.json").read_text())
    if manifest["target"] != str(target):
        raise SystemExit("Backup belongs to another target; pass its --target explicitly.")
    # Check ALL destinations before making changes.
    for item in manifest["files"]:
        relative = Path(item["path"])
        if relative.is_absolute() or ".." in relative.parts:
            raise SystemExit("Invalid backup path")
        dest = target / relative
        check_parents(dest, target)
        if identity(dest) != item["installed"]:
            raise SystemExit(f"Changed since installation; refusing to overwrite: {dest}")
        if item["previous"] and not exists(directory / "files" / relative):
            raise SystemExit(f"Missing backup: {relative}")
    for item in reversed(manifest["files"]):
        dest = target / item["path"]
        print("Restore:", dest)
        if not dry_run:
            dest.unlink()
            if item["previous"]:
                shutil.move(str(directory / "files" / item["path"]), str(dest))
    if not dry_run:
        (directory / "restored.json").write_text(json.dumps(manifest, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile", choices=["desktop", "thinkpad"], default="desktop")
    parser.add_argument("--target", type=Path, default=Path.home())
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--restore", type=Path)
    args = parser.parse_args()
    if os.geteuid() == 0:
        raise SystemExit("Run as the destination user, never with sudo.")
    target = args.target.expanduser().resolve()
    if not target.is_dir() or target == Path("/"):
        raise SystemExit("Target must be an existing home/test directory.")
    if args.restore:
        restore(args.restore, target, args.dry_run)
        return
    if target == ROOT or ROOT.is_relative_to(target / ".config"):
        raise SystemExit("Clone must be outside managed configuration directories.")
    operations = []
    for source in sorted((ROOT / "home").rglob("*")):
        if source.is_file():
            dest = target / source.relative_to(ROOT / "home")
            operations.append((dest, source, None))
    # Applications that rewrite their own preferences get a first-install seed.
    for source in sorted((ROOT / "seeds").rglob("*")):
        if source.is_file():
            dest = target / source.relative_to(ROOT / "seeds")
            if not exists(dest):
                operations.append((dest, None, source.read_text()))
    profile = (ROOT / "profiles" / f"{args.profile}.conf").read_text()
    if args.profile == "thinkpad":
        launcher = target / ".local/bin/waybar-thinkpad"
        operations.append((launcher, ROOT / "profiles/waybar-thinkpad", None))
        # Sway passes swaybar_command directly to exec, without shell parsing.
        profile += f"\nbar main {{\n    swaybar_command {json.dumps(str(launcher), ensure_ascii=False)}\n}}\n"
        operations.append((target / ".config/waybar/thinkpad.json", None,
                           (ROOT / "profiles/waybar-thinkpad.json").read_text()))
    else:
        # Override a previous ThinkPad profile when switching back to desktop.
        profile += "\nbar main {\n    swaybar_command waybar\n}\n"
    operations.append((target / ".config/sway/host.d/10-profile.conf", None, profile))
    directories = []
    for relative in ("Applications", "Documents", "Downloads", "Games/Ports",
                     "Games/Recomp", "Games/ROMs", "Images", "Projects", ".local/bin",
                     ".local/share", ".config/sway/local.d"):
        directory = target / relative
        check_parents(directory / ".directory-check", target)
        if not directory.exists():
            directories.append(directory)
    changes = []
    for dest, source, content in operations:
        check_parents(dest, target)
        if dest.is_dir() and not dest.is_symlink():
            raise SystemExit(f"Expected a file, found directory: {dest}")
        same = ((source is not None and dest.is_symlink() and dest.resolve() == source)
                or (content is not None and dest.is_file() and not dest.is_symlink()
                    and dest.read_text() == content))
        if not same:
            changes.append((dest, source, content))
    if not changes and not directories:
        print("Already installed; no changes.")
        return
    for directory in directories:
        print("Create directory:", directory)
    for dest, _, _ in changes:
        print(("Back up and install: " if exists(dest) else "Install: ") + str(dest))
    if args.dry_run:
        print("Dry run; no files changed.")
        return
    for directory in directories:
        directory.mkdir(parents=True, exist_ok=True)
    if not changes:
        return
    backup_root = target / ".local/state/dotfiles/backups"
    check_parents(backup_root / "placeholder", target)
    backup_root.mkdir(parents=True, exist_ok=True)
    stamp = datetime.datetime.now().strftime("%Y%m%dT%H%M%S-")
    backup = Path(tempfile.mkdtemp(prefix=stamp, dir=backup_root))
    manifest = {"target": str(target), "repository": str(ROOT), "files": []}
    for dest, source, content in changes:
        relative = str(dest.relative_to(target))
        previous = exists(dest)
        installed = ({"link": str(source)} if source else
                     {"sha256": hashlib.sha256(content.encode()).hexdigest()})
        item = {"path": relative, "previous": previous, "installed": installed}
        # Persist recovery information BEFORE touching the old file.
        manifest["files"].append(item)
        (backup / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
        dest.parent.mkdir(parents=True, exist_ok=True)
        if previous:
            saved = backup / "files" / relative
            saved.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(str(dest), str(saved))
        if source:
            dest.symlink_to(source)
        else:
            dest.write_text(content)
    print("Backup:", backup)
    print("Restore with:", f'python3 "{ROOT / "install.py"}" --target "{target}" --restore "{backup}"')
    print("Installed. No reload, service restart, package install or shell change was performed.")


if __name__ == "__main__":
    main()
