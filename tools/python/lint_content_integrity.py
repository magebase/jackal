#!/usr/bin/env python3
"""Strict content lint checks for duplicate IDs and illegal top-level fields."""

from __future__ import annotations

import json
import sys
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class ContentRule:
    name: str
    glob: str
    allowed_fields: set[str]
    requires_id: bool = True


ROOT = Path(__file__).resolve().parents[2]

RULES: tuple[ContentRule, ...] = (
    ContentRule(
        name="cards",
        glob="src/core/content/cards/**/*.json",
        allowed_fields={"id", "name", "cardType", "arcanaCost", "effects", "text", "tags", "targetMode"},
    ),
    ContentRule(
        name="enemies",
        glob="src/core/content/enemies/**/*.json",
        allowed_fields={"id", "name", "hp", "intentPattern", "tags"},
    ),
    ContentRule(
        name="bosses",
        glob="src/core/content/bosses/**/*.json",
        allowed_fields={"id", "name", "hp", "mechanic", "intentPattern", "tags"},
    ),
    ContentRule(
        name="classes",
        glob="src/core/content/classes/**/*.json",
        allowed_fields={"id", "name", "starter_shard_id", "starter_deck", "weighted_relic_pool"},
    ),
    ContentRule(
        name="progression",
        glob="src/core/content/progression/**/*.json",
        allowed_fields={"unlocks_by_tier"},
        requires_id=False,
    ),
)


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def lint_rule(root: Path, rule: ContentRule) -> list[str]:
    errors: list[str] = []
    seen_ids: dict[str, Path] = {}

    for path in sorted(root.glob(rule.glob)):
        if not path.is_file():
            continue
        try:
            data = _load_json(path)
        except Exception as exc:  # fail loud
            errors.append(f"{rule.name}:{path.relative_to(root)}:invalid_json:{exc}")
            continue

        if not isinstance(data, dict):
            errors.append(f"{rule.name}:{path.relative_to(root)}:invalid_object")
            continue

        illegal_fields = sorted(set(data.keys()) - rule.allowed_fields)
        for field in illegal_fields:
            errors.append(f"{rule.name}:{path.relative_to(root)}:illegal_field:{field}")

        if not rule.requires_id:
            continue

        item_id = str(data.get("id", "")).strip()
        if not item_id:
            errors.append(f"{rule.name}:{path.relative_to(root)}:missing_id")
            continue

        if item_id in seen_ids:
            errors.append(
                f"{rule.name}:{path.relative_to(root)}:duplicate_id:{item_id}:first_seen={seen_ids[item_id].relative_to(root)}"
            )
        else:
            seen_ids[item_id] = path

    return errors


def lint_content(root: Path = ROOT) -> list[str]:
    errors: list[str] = []
    for rule in RULES:
        errors.extend(lint_rule(root, rule))
    return errors


def main() -> int:
    errors = lint_content(ROOT)
    if errors:
        for err in errors:
            print(f"LINT ERROR: {err}", file=sys.stderr)
        print(f"Content lint failed with {len(errors)} error(s).", file=sys.stderr)
        return 1
    print("Content lint passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
