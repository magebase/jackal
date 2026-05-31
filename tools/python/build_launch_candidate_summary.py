#!/usr/bin/env python3
"""Combine release artifacts into one launch-candidate summary."""

from __future__ import annotations

import json
from pathlib import Path

ARTIFACTS = Path("artifacts")
JSON_OUT = ARTIFACTS / "launch_candidate_summary.json"
MD_OUT = ARTIFACTS / "launch_candidate_summary.md"

FILES = {
    "checklist": "release_checklist_report.json",
    "parity": "release_seed_parity_report.json",
    "corruption": "save_corruption_report.json",
    "balance": "balance_harness_report.json",
    "placeholder_scan": "release_checklist_report.json",
}


def _read(name: str) -> dict:
    path = ARTIFACTS / name
    if not path.exists():
        return {"ok": False, "error": f"missing:{name}"}
    return json.loads(path.read_text(encoding="utf-8"))


def build_summary() -> dict:
    checklist = _read(FILES["checklist"])
    parity = _read(FILES["parity"])
    corruption = _read(FILES["corruption"])
    balance = _read(FILES["balance"])

    placeholder_ok = False
    for check in checklist.get("checks", []):
        if "scan_placeholders.py" in str(check.get("command", "")):
            placeholder_ok = bool(check.get("ok", False))
            break

    overall_ok = bool(checklist.get("ok", False)) and bool(parity.get("ok", False)) and bool(corruption.get("ok", False)) and bool(balance.get("ok", False)) and placeholder_ok
    return {
        "ok": overall_ok,
        "checklist": checklist,
        "release_seed_parity": parity,
        "save_corruption": corruption,
        "balance": balance,
        "placeholder_scan": {"ok": placeholder_ok},
    }


def main() -> int:
    ARTIFACTS.mkdir(parents=True, exist_ok=True)
    summary = build_summary()
    JSON_OUT.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")

    lines = [
        "# Launch Candidate Summary",
        "",
        f"- status: {'PASS' if summary.get('ok', False) else 'FAIL'}",
        f"- checklist: {'PASS' if summary.get('checklist', {}).get('ok', False) else 'FAIL'}",
        f"- parity: {'PASS' if summary.get('release_seed_parity', {}).get('ok', False) else 'FAIL'}",
        f"- save_corruption: {'PASS' if summary.get('save_corruption', {}).get('ok', False) else 'FAIL'}",
        f"- balance: {'PASS' if summary.get('balance', {}).get('ok', False) else 'FAIL'}",
        f"- placeholder_scan: {'PASS' if summary.get('placeholder_scan', {}).get('ok', False) else 'FAIL'}",
        "",
        "## Balance Details",
        f"- spread: {int(summary.get('balance', {}).get('spread', 0))}",
        f"- threshold: {int(summary.get('balance', {}).get('spread_threshold', 0))}",
    ]
    MD_OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return 0 if summary.get("ok", False) else 1


if __name__ == "__main__":
    raise SystemExit(main())
