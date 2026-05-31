#!/usr/bin/env python3
"""Build a markdown summary from Godot smoke artifact JSON files."""

from __future__ import annotations

import json
from pathlib import Path

ARTIFACTS_DIR = Path("artifacts")
OUT_MD = ARTIFACTS_DIR / "ci_phase_summary.md"


def _read_json(path: Path) -> dict:
    if not path.exists():
        return {"ok": False, "error": f"missing:{path.name}"}
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:  # fail loud in summary
        return {"ok": False, "error": f"invalid_json:{path.name}:{exc}"}


def _line_status(ok: bool) -> str:
    return "PASS" if ok else "FAIL"


def main() -> int:
    ARTIFACTS_DIR.mkdir(parents=True, exist_ok=True)

    replay = _read_json(ARTIFACTS_DIR / "replay_smoke_report.json")
    matrix = _read_json(ARTIFACTS_DIR / "codec_matrix_report.json")
    catalog = _read_json(ARTIFACTS_DIR / "replay_catalog_report.json")
    parity = _read_json(ARTIFACTS_DIR / "release_seed_parity_report.json")
    corruption = _read_json(ARTIFACTS_DIR / "save_corruption_report.json")
    balance = _read_json(ARTIFACTS_DIR / "balance_harness_report.json")

    replay_ok = bool(replay.get("ok", False))
    matrix_ok = bool(matrix.get("ok", False))
    catalog_ok = bool(catalog.get("ok", False))
    parity_ok = bool(parity.get("ok", False))
    corruption_ok = bool(corruption.get("ok", False))
    balance_ok = bool(balance.get("ok", False))

    checks = matrix.get("checks", []) if isinstance(matrix.get("checks"), list) else []

    lines = [
        "# Phase Smoke Summary",
        "",
        f"- replay_smoke: {_line_status(replay_ok)}",
        f"- codec_matrix: {_line_status(matrix_ok)}",
        f"- replay_catalog: {_line_status(catalog_ok)}",
        f"- release_seed_parity: {_line_status(parity_ok)}",
        f"- save_corruption: {_line_status(corruption_ok)}",
        f"- balance_harness: {_line_status(balance_ok)}",
        "",
        "## Codec Matrix Checks",
    ]

    if checks:
        for check in checks:
            name = str(check.get("name", "unknown"))
            ok = bool(check.get("ok", False))
            err = str(check.get("error_code", check.get("error", "")))
            suffix = f" ({err})" if err else ""
            lines.append(f"- {name}: {_line_status(ok)}{suffix}")
    else:
        lines.append("- no checks found")

    lines.extend([
        "",
        "## Replay Catalog",
        f"- entries: {int(catalog.get('count', 0))}",
        "",
        "## Release Seed Parity",
        f"- mismatches: {len(parity.get('mismatches', [])) if isinstance(parity.get('mismatches', []), list) else 0}",
        "",
        "## Save Corruption",
        f"- checks: {len(corruption.get('checks', [])) if isinstance(corruption.get('checks', []), list) else 0}",
        "",
        "## Balance Harness",
        f"- spread: {int(balance.get('spread', 0))}",
    ])

    OUT_MD.write_text("\n".join(lines) + "\n", encoding="utf-8")

    # Fail loud if any smoke failed.
    return 0 if replay_ok and matrix_ok and catalog_ok and parity_ok and corruption_ok and balance_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
