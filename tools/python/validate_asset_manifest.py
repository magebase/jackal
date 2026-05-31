#!/usr/bin/env python3
"""Validate current assets against frozen manifest."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from build_asset_manifest import ROOT, collect_entries

DEFAULT_MANIFEST = ROOT / "docs" / "release" / "asset_manifest.json"


def validate_manifest(manifest_path: Path = DEFAULT_MANIFEST) -> tuple[bool, list[str]]:
    if not manifest_path.exists():
        return False, [f"missing_manifest:{manifest_path}"]

    data = json.loads(manifest_path.read_text(encoding="utf-8"))
    expected_entries = data.get("entries", [])
    actual_entries = collect_entries(ROOT)

    expected_map = {entry["path"]: entry for entry in expected_entries}
    actual_map = {entry["path"]: entry for entry in actual_entries}

    errors: list[str] = []

    missing = sorted(set(expected_map) - set(actual_map))
    extra = sorted(set(actual_map) - set(expected_map))
    for path in missing:
        errors.append(f"missing_asset:{path}")
    for path in extra:
        errors.append(f"unexpected_asset:{path}")

    for path in sorted(set(expected_map) & set(actual_map)):
        expected = expected_map[path]
        actual = actual_map[path]
        if int(expected.get("size", -1)) != int(actual.get("size", -2)):
            errors.append(f"size_mismatch:{path}")
        if str(expected.get("sha256", "")) != str(actual.get("sha256", "")):
            errors.append(f"hash_mismatch:{path}")

    return len(errors) == 0, errors


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--manifest", type=Path, default=DEFAULT_MANIFEST)
    args = parser.parse_args()

    ok, errors = validate_manifest(args.manifest)
    if not ok:
        for err in errors:
            print(f"ASSET MANIFEST ERROR: {err}", file=sys.stderr)
        print("Asset manifest validation failed.", file=sys.stderr)
        return 1
    print("Asset manifest validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
