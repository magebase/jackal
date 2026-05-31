from __future__ import annotations

import json
from pathlib import Path

from build_launch_candidate_summary import build_summary


def test_build_summary_combines_artifacts(tmp_path: Path, monkeypatch) -> None:
    artifacts = tmp_path / "artifacts"
    artifacts.mkdir()
    (artifacts / "release_checklist_report.json").write_text(json.dumps({"ok": True, "checks": [{"command": "python tools/python/scan_placeholders.py", "ok": True}]}), encoding="utf-8")
    (artifacts / "release_seed_parity_report.json").write_text(json.dumps({"ok": True}), encoding="utf-8")
    (artifacts / "save_corruption_report.json").write_text(json.dumps({"ok": True}), encoding="utf-8")
    (artifacts / "balance_harness_report.json").write_text(json.dumps({"ok": True}), encoding="utf-8")

    monkeypatch.chdir(tmp_path)
    summary = build_summary()
    assert summary["ok"] is True
    assert summary["placeholder_scan"]["ok"] is True
