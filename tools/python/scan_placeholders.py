#!/usr/bin/env python3
"""Fail-loud placeholder scanner for launch-quality gates."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PATTERNS = (
    re.compile(r"\bTODO\b"),
    re.compile(r"\bTBD\b"),
    re.compile(r"coming soon", re.IGNORECASE),
)
LITERAL_PATTERNS = (
    "job-placeholder",
    "output-placeholder",
)
INCLUDE = ("src", "scenes", "docs", "test", ".github/workflows")
SKIP = {".godot", ".venv", "artifacts", "addons", ".git"}
SKIP_FILES = {
    "docs/assets/asset_manifest.example.json",
}


def scan(root: Path = ROOT) -> list[str]:
    findings: list[str] = []
    for include in INCLUDE:
        base = root / include
        if not base.exists():
            continue
        for path in base.rglob("*"):
            if not path.is_file():
                continue
            if any(part in SKIP for part in path.parts):
                continue
            rel = str(path.relative_to(root)).replace("\\", "/")
            if rel in SKIP_FILES:
                continue
            if path.suffix.lower() not in {".gd", ".md", ".yml", ".yaml", ".json", ".txt"}:
                continue
            text = path.read_text(encoding="utf-8", errors="ignore")
            for idx, line in enumerate(text.splitlines(), start=1):
                for pattern in PATTERNS:
                    if pattern.search(line):
                        findings.append(f"{path.relative_to(root)}:{idx}:{line.strip()}")
                        break
                else:
                    for literal in LITERAL_PATTERNS:
                        if literal in line:
                            findings.append(f"{path.relative_to(root)}:{idx}:{line.strip()}")
                            break
    return findings


def main() -> int:
    findings = scan(ROOT)
    if findings:
        for finding in findings:
            print(f"PLACEHOLDER ERROR: {finding}", file=sys.stderr)
        print(f"Placeholder scan failed with {len(findings)} finding(s).", file=sys.stderr)
        return 1
    print("Placeholder scan passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
