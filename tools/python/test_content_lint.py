from __future__ import annotations

import json
from pathlib import Path

from lint_content_integrity import ContentRule, lint_rule


def _write(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload), encoding="utf-8")


def test_lint_rule_reports_illegal_fields_and_duplicate_ids(tmp_path: Path) -> None:
    _write(
        tmp_path / "src/core/content/cards/base/a.json",
        {
            "id": "BYTE_STRIKE",
            "name": "Byte Strike",
            "cardType": "attack",
            "arcanaCost": 1,
            "effects": {"damage": 6},
            "text": "Deal 6 damage.",
            "illegal": True,
        },
    )
    _write(
        tmp_path / "src/core/content/cards/base/b.json",
        {
            "id": "BYTE_STRIKE",
            "name": "Byte Strike 2",
            "cardType": "attack",
            "arcanaCost": 1,
            "effects": {"damage": 6},
            "text": "Deal 6 damage.",
        },
    )

    rule = ContentRule(
        name="cards",
        glob="src/core/content/cards/**/*.json",
        allowed_fields={"id", "name", "cardType", "arcanaCost", "effects", "text"},
    )

    errors = lint_rule(tmp_path, rule)
    assert any(":illegal_field:illegal" in error for error in errors)
    assert any(":duplicate_id:BYTE_STRIKE" in error for error in errors)


def test_lint_rule_reports_missing_id_when_required(tmp_path: Path) -> None:
    _write(
        tmp_path / "src/core/content/enemies/e.json",
        {
            "name": "Enemy",
            "hp": 10,
            "intentPattern": [{"type": "attack", "amount": 3}],
            "tags": [],
        },
    )

    rule = ContentRule(
        name="enemies",
        glob="src/core/content/enemies/**/*.json",
        allowed_fields={"id", "name", "hp", "intentPattern", "tags"},
    )

    errors = lint_rule(tmp_path, rule)
    assert any(":missing_id" in error for error in errors)


def test_lint_rule_does_not_require_id_when_disabled(tmp_path: Path) -> None:
    _write(tmp_path / "src/core/content/progression/unlocks.json", {"unlocks_by_tier": {"1": ["A"]}})

    rule = ContentRule(
        name="progression",
        glob="src/core/content/progression/**/*.json",
        allowed_fields={"unlocks_by_tier"},
        requires_id=False,
    )

    errors = lint_rule(tmp_path, rule)
    assert errors == []
