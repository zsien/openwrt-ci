"""Collect already-built kmods and their available APK dependencies from LibWrt."""

import json
import os
import re
import subprocess
import tempfile
from pathlib import Path


def select_packages(packages):
    by_name = {p["name"]: p for p in packages}
    providers = {}
    for package in packages:
        for alias in package.get("provides", []):
            providers.setdefault(alias.split("=")[0], package["name"])

    pending = [name for name in by_name if name.startswith("kmod-")]
    if not pending:
        raise SystemExit("No kmod APKs found")
    selected = set()
    missing = set()
    while pending:
        name = pending.pop()
        if name in selected:
            continue
        selected.add(name)
        for dep in by_name[name].get("depends", []):
            if dep.startswith("!"):
                continue
            required = re.split(r"[<>=~]", dep, maxsplit=1)[0]
            # The running kernel is supplied by the firmware, never by this feed.
            if required == "kernel":
                continue
            if required in by_name:
                pending.append(required)
            elif required in providers:
                pending.append(providers[required])
            else:
                missing.add(required)
    if missing:
        print("::warning::Dependencies not in this build: " + " ".join(sorted(missing)))
    return [by_name[name] for name in sorted(selected)]


def main():
    workspace = Path(os.environ["GITHUB_WORKSPACE"])
    apk = Path("staging_dir/host/bin/apk")
    files = [p for root in ("bin/targets", "bin/packages")
             for p in Path(root).rglob("*.apk") if not p.is_symlink()]
    if not files:
        raise SystemExit("No APKs found")
    with tempfile.TemporaryDirectory() as directory:
        index = Path(directory) / "candidates.adb"
        subprocess.run([apk, "mkndx", "--keys-dir", workspace / "keys/apk",
                        "--output", index, *files], check=True)
        raw = subprocess.check_output([apk, "adbdump", "--format", "json", index])
    selected = select_packages(json.loads(raw)["packages"])
    feed = workspace / "obs-feed"
    feed.mkdir()
    paths = {p.name: p for p in files}
    for pkg in selected:
        filename = f"{pkg['name']}-{pkg['version']}.apk"
        os.link(paths[filename], feed / filename)
    count = sum(p["name"].startswith("kmod-") for p in selected)
    print(f"Collected {count} kmods and {len(selected) - count} dependencies")


if __name__ == "__main__":
    main()
