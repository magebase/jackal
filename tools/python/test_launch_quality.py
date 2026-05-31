from __future__ import annotations

from pathlib import Path

from scan_placeholders import scan


def test_placeholder_scanner_finds_placeholder_text(tmp_path: Path) -> None:
    docs = tmp_path / "docs"
    docs.mkdir(parents=True, exist_ok=True)
    (docs / "a.md").write_text("job-placeholder\n", encoding="utf-8")
    findings = scan(tmp_path)
    assert findings


def test_placeholder_scanner_ignores_clean_text(tmp_path: Path) -> None:
    docs = tmp_path / "docs"
    docs.mkdir(parents=True, exist_ok=True)
    (docs / "a.md").write_text("release ready\n", encoding="utf-8")
    findings = scan(tmp_path)
    assert findings == []
