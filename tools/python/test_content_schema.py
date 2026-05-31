from __future__ import annotations

import json
from pathlib import Path

from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[2]
SCHEMAS = ROOT / "docs" / "schemas"
CARDS = ROOT / "src" / "core" / "content" / "cards"


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def test_card_examples_match_schema() -> None:
    schema = _load_json(SCHEMAS / "card.schema.json")
    validator = Draft202012Validator(schema)

    for path in sorted(CARDS.glob("**/*.json")):
        data = _load_json(path)
        errors = sorted(validator.iter_errors(data), key=lambda e: e.path)
        assert not errors, f"Card schema errors in {path}: {errors}"
