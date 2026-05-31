#!/usr/bin/env python3
"""Validate release packaging preconditions."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

REQUIRED_FILES = (
    "project.godot",
    "icon.svg",
    "src/core/combat/combat_state.gd",
    "src/game/run_controller.gd",
    "src/ui/combat_shell.gd",
    "docs/release/asset_manifest.json",
    "docs/release/contracts_freeze.json",
    ".github/workflows/ci.yml",
    ".github/workflows/nightly-replay-smoke.yml",
)


def validate_packaging(root: Path = ROOT) -> tuple[bool, list[str]]:
    errors: list[str] = []
    for rel in REQUIRED_FILES:
        if not (root / rel).exists():
            errors.append(f"missing_required_file:{rel}")
    return len(errors) == 0, errors


def main() -> int:
    ok, errors = validate_packaging(ROOT)
    if not ok:
        for err in errors:
            print(f"PACKAGING ERROR: {err}", file=sys.stderr)
        print("Packaging validation failed.", file=sys.stderr)
        return 1
    print("Packaging validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
