#!/usr/bin/env python3
"""Build deterministic asset manifest for release validation."""

from __future__ import annotations

import argparse
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "docs" / "release" / "asset_manifest.json"
TARGET_GLOBS = (
    "src/core/content/**/*.json",
    "docs/schemas/*.json",
    "project.godot",
    "icon.svg",
)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(8192), b""):
            h.update(chunk)
    return h.hexdigest()


def collect_entries(root: Path = ROOT) -> list[dict]:
    files: set[Path] = set()
    for pattern in TARGET_GLOBS:
        files.update(p for p in root.glob(pattern) if p.is_file())
    entries = []
    for path in sorted(files):
        entries.append(
            {
                "path": str(path.relative_to(root)).replace("\\", "/"),
                "size": path.stat().st_size,
                "sha256": sha256_file(path),
            }
        )
    return entries


def build_manifest(root: Path = ROOT) -> dict:
    entries = collect_entries(root)
    return {
        "schema_version": 1,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "entry_count": len(entries),
        "entries": entries,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args()

    manifest = build_manifest(ROOT)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"Asset manifest written: {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
