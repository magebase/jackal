#!/usr/bin/env python3
"""Validate card/class/progression JSON content against local JSON Schemas.

This script is intentionally strict and exits non-zero on first invalid file.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

try:
    import jsonschema
except ImportError:
    print("Missing dependency: jsonschema. Install via tools/python/requirements.txt", file=sys.stderr)
    sys.exit(2)

ROOT = Path(__file__).resolve().parents[2]
SCHEMAS = ROOT / "docs" / "schemas"

CARD_SCHEMA = json.loads((SCHEMAS / "card.schema.json").read_text())
ENEMY_SCHEMA = json.loads((SCHEMAS / "enemy.schema.json").read_text())
BOSS_SCHEMA = json.loads((SCHEMAS / "boss.schema.json").read_text())
CLASS_SCHEMA = {
    "type": "object",
    "required": ["id", "name", "starter_shard_id", "starter_deck", "weighted_relic_pool"],
    "properties": {
        "id": {"type": "string", "minLength": 1},
        "name": {"type": "string", "minLength": 1},
        "starter_shard_id": {"type": "string", "minLength": 1},
        "starter_deck": {"type": "array", "items": {"type": "string"}, "minItems": 1},
        "weighted_relic_pool": {"type": "object"},
    },
    "additionalProperties": False,
}
UNLOCK_SCHEMA = {
    "type": "object",
    "required": ["unlocks_by_tier"],
    "properties": {
        "unlocks_by_tier": {
            "type": "object",
            "additionalProperties": {
                "type": "array",
                "items": {"type": "string"},
            },
        }
    },
    "additionalProperties": False,
}


def validate_glob(glob: str, schema: dict) -> int:
    errors = 0
    for path in sorted(ROOT.glob(glob)):
        if not path.is_file():
            continue
        data = json.loads(path.read_text())
        try:
            jsonschema.validate(instance=data, schema=schema)
        except jsonschema.ValidationError as exc:
            errors += 1
            print(f"INVALID: {path.relative_to(ROOT)} -> {exc.message}", file=sys.stderr)
    return errors


def main() -> int:
    errors = 0
    errors += validate_glob("src/core/content/cards/**/*.json", CARD_SCHEMA)
    errors += validate_glob("src/core/content/enemies/**/*.json", ENEMY_SCHEMA)
    errors += validate_glob("src/core/content/bosses/**/*.json", BOSS_SCHEMA)
    errors += validate_glob("src/core/content/classes/**/*.json", CLASS_SCHEMA)
    errors += validate_glob("src/core/content/progression/**/*.json", UNLOCK_SCHEMA)

    if errors:
        print(f"Schema validation failed with {errors} error(s).", file=sys.stderr)
        return 1
    print("Schema validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
