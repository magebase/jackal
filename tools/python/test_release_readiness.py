from __future__ import annotations

import json
from pathlib import Path

from build_asset_manifest import build_manifest
from build_launch_candidate_summary import build_summary
from freeze_contracts import build_snapshot, check_snapshot
from validate_packaging import validate_packaging


def test_build_manifest_has_entries() -> None:
    manifest = build_manifest()
    assert manifest["entry_count"] > 0
    assert len(manifest["entries"]) == manifest["entry_count"]


def test_contract_snapshot_has_codec_entries() -> None:
    snapshot = build_snapshot()
    paths = {entry.get("path") for entry in snapshot.get("entries", [])}
    assert "src/core/combat/replay_codec.gd" in paths
    assert "src/game/run_save_codec.gd" in paths


def test_packaging_validation_passes_for_repo() -> None:
    ok, errors = validate_packaging()
    assert ok, f"Unexpected packaging errors: {errors}"


def test_contract_check_roundtrip(tmp_path: Path) -> None:
    snapshot = build_snapshot()
    out = tmp_path / "contracts_freeze.json"
    out.write_text(json.dumps(snapshot), encoding="utf-8")
    existing = json.loads(out.read_text(encoding="utf-8"))
    ok, errs = check_snapshot(snapshot, existing)
    assert ok, errs


def test_launch_candidate_summary_builds_from_artifacts(tmp_path: Path, monkeypatch) -> None:
    artifacts = tmp_path / "artifacts"
    artifacts.mkdir()
    (artifacts / "release_checklist_report.json").write_text(json.dumps({"ok": True, "checks": [{"command": "python tools/python/scan_placeholders.py", "ok": True}]}), encoding="utf-8")
    (artifacts / "release_seed_parity_report.json").write_text(json.dumps({"ok": True}), encoding="utf-8")
    (artifacts / "save_corruption_report.json").write_text(json.dumps({"ok": True}), encoding="utf-8")
    (artifacts / "balance_harness_report.json").write_text(json.dumps({"ok": True}), encoding="utf-8")
    monkeypatch.chdir(tmp_path)
    summary = build_summary()
    assert summary["ok"] is True
