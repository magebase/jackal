#!/usr/bin/env python3
"""Automated release checklist runner for Phase 8 readiness."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ARTIFACTS = ROOT / "artifacts"

def _checks() -> tuple[list[str], ...]:
    return (
        [sys.executable, "tools/python/validate_content_schemas.py"],
        [sys.executable, "tools/python/lint_content_integrity.py"],
        [sys.executable, "tools/python/scan_placeholders.py"],
        [sys.executable, "tools/python/validate_asset_manifest.py"],
        [sys.executable, "tools/python/validate_packaging.py"],
        [sys.executable, "tools/python/freeze_contracts.py", "--check"],
    )


def run_checks() -> dict:
    results = []
    ok = True
    for cmd in _checks():
        proc = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
        passed = proc.returncode == 0
        results.append(
            {
                "command": " ".join(cmd),
                "ok": passed,
                "exit_code": proc.returncode,
                "stdout": proc.stdout[-3000:],
                "stderr": proc.stderr[-3000:],
            }
        )
        if not passed:
            ok = False
    return {"ok": ok, "checks": results}


def write_outputs(report: dict) -> None:
    ARTIFACTS.mkdir(parents=True, exist_ok=True)
    (ARTIFACTS / "release_checklist_report.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    lines = ["# Release Checklist", "", f"- status: {'PASS' if report.get('ok', False) else 'FAIL'}", "", "## Checks"]
    for check in report.get("checks", []):
        status = "PASS" if check.get("ok", False) else "FAIL"
        lines.append(f"- {status} | {check.get('command', '')}")
    (ARTIFACTS / "release_checklist_report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    report = run_checks()
    write_outputs(report)
    if not report.get("ok", False):
        print("Release checklist failed.", file=sys.stderr)
        return 1
    print("Release checklist passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
