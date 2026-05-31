#!/usr/bin/env python3
"""Pre-release soak harness for deterministic smoke scripts."""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ARTIFACTS = ROOT / "artifacts"

SCRIPTS = (
    "res://tools/godot/replay_smoke_runner.gd",
    "res://tools/godot/codec_matrix_runner.gd",
    "res://tools/godot/replay_catalog_runner.gd",
)


def run_soak(iterations: int, godot_bin: str) -> dict:
    checks = []
    ok = True
    for i in range(iterations):
        for script in SCRIPTS:
            cmd = [godot_bin, "--headless", "--path", str(ROOT), "--script", script]
            proc = subprocess.run(cmd, capture_output=True, text=True)
            passed = proc.returncode == 0
            checks.append(
                {
                    "iteration": i + 1,
                    "script": script,
                    "ok": passed,
                    "exit_code": proc.returncode,
                    "stdout": proc.stdout[-3000:],
                    "stderr": proc.stderr[-3000:],
                }
            )
            if not passed:
                ok = False
                break
        if not ok:
            break
    return {"ok": ok, "iterations": iterations, "checks": checks}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--iterations", type=int, default=3)
    parser.add_argument("--godot-bin", default=os.environ.get("GODOT_BIN", "godot"))
    args = parser.parse_args()

    report = run_soak(args.iterations, args.godot_bin)
    ARTIFACTS.mkdir(parents=True, exist_ok=True)
    out = ARTIFACTS / "pre_release_soak_report.json"
    out.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    if not report.get("ok", False):
        print("Pre-release soak failed.", file=sys.stderr)
        return 1
    print("Pre-release soak passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
