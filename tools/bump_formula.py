#!/usr/bin/env python3
"""bump_formula.py: point Formula/<name>.rb at the newest sdist of its PyPI project.

Usage: bump_formula.py [NAME]   (NAME defaults to dmt)

Reads https://pypi.org/pypi/<project>/json (PYPI_PROJECT maps a formula to
its PyPI project), picks the highest version that has
an sdist (pre-releases included, since dmt is in alpha), and
rewrites the formula's `url` and `sha256` when they differ. Prints the
version it set, or nothing when the formula is already current. Needs
`packaging`.
"""
from __future__ import annotations

import json
import re
import sys
import urllib.request
from pathlib import Path

from packaging.version import Version

FORMULA_DIR = Path(__file__).resolve().parents[1] / "Formula"
PYPI_PROJECT = {"dmt": "biform-dmt"}


def newest_sdist(data: dict) -> tuple[str, str, str] | None:
    best = None
    for version, files in data["releases"].items():
        sdists = [f for f in files if f.get("packagetype") == "sdist" and not f.get("yanked")]
        if sdists and (best is None or Version(version) > Version(best[0])):
            best = (version, sdists[0]["url"], sdists[0]["digests"]["sha256"])
    return best


def main() -> int:
    name = sys.argv[1] if len(sys.argv) > 1 else "dmt"
    formula = FORMULA_DIR / f"{name}.rb"
    project = PYPI_PROJECT.get(name, name)
    with urllib.request.urlopen(f"https://pypi.org/pypi/{project}/json", timeout=30) as resp:
        data = json.load(resp)
    found = newest_sdist(data)
    if found is None:
        print("no sdist on PyPI", file=sys.stderr)
        return 1
    version, url, sha = found
    text = formula.read_text()
    new = re.sub(r'^(\s*url ")[^"]+(")', rf"\g<1>{url}\g<2>", text, count=1, flags=re.M)
    new = re.sub(r'^(\s*sha256 ")[0-9a-f]+(")', rf"\g<1>{sha}\g<2>", new, count=1, flags=re.M)
    if new != text:
        formula.write_text(new)
        print(version)
    return 0


if __name__ == "__main__":
    sys.exit(main())
