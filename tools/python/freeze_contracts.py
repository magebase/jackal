#!/usr/bin/env python3
"""Freeze codec/schema contract snapshot for release gating."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs" / "release" / "contracts_freeze.json"

CONTRACT_FILES = (
    "src/core/combat/replay_codec.gd",
    "src/core/combat/combat_snapshot_codec.gd",
    "src/game/run_save_codec.gd",
    "docs/schemas/card.schema.json",
    "docs/schemas/enemy.schema.json",
    "docs/schemas/boss.schema.json",
)

VERSION_PATTERN = re.compile(r"SCHEMA_VERSION\s*:=\s*(\d+)")


def _sha(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(8192), b""):
            h.update(chunk)
    return h.hexdigest()


def build_snapshot(root: Path = ROOT) -> dict:
    entries = []
    for rel in CONTRACT_FILES:
        path = root / rel
        if not path.exists():
            entries.append({"path": rel, "missing": True})
            continue
        text = path.read_text(encoding="utf-8")
        match = VERSION_PATTERN.search(text)
        entries.append(
            {
                "path": rel,
                "sha256": _sha(path),
                "schema_version": int(match.group(1)) if match else None,
            }
        )
    return {
        "schema_version": 1,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "entries": entries,
    }


def check_snapshot(snapshot: dict, existing: dict) -> tuple[bool, list[str]]:
    errs: list[str] = []
    expected = {e.get("path"): e for e in existing.get("entries", [])}
    actual = {e.get("path"): e for e in snapshot.get("entries", [])}
    for path in sorted(set(expected) | set(actual)):
        if path not in expected:
            errs.append(f"unexpected_contract_entry:{path}")
            continue
        if path not in actual:
            errs.append(f"missing_contract_entry:{path}")
            continue
        e = expected[path]
        a = actual[path]
        if e.get("sha256") != a.get("sha256"):
            errs.append(f"contract_hash_mismatch:{path}")
        if e.get("schema_version") != a.get("schema_version"):
            errs.append(f"contract_version_mismatch:{path}")
    return len(errs) == 0, errs


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    snapshot = build_snapshot(ROOT)

    if not args.check:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(json.dumps(snapshot, indent=2) + "\n", encoding="utf-8")
        print(f"Contracts frozen: {OUT}")
        return 0

    if not OUT.exists():
        print("Contracts freeze file missing. Run freeze_contracts.py first.", file=sys.stderr)
        return 1

    existing = json.loads(OUT.read_text(encoding="utf-8"))
    ok, errs = check_snapshot(snapshot, existing)
    if not ok:
        for err in errs:
            print(f"CONTRACT FREEZE ERROR: {err}", file=sys.stderr)
        return 1
    print("Contracts freeze check passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
