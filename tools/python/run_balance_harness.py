#!/usr/bin/env python3
"""Wrap the Godot-backed balance harness runner and emit artifacts."""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot-bin", default=os.environ.get("GODOT_BIN", "godot"))
    args = parser.parse_args()

    cmd = [args.godot_bin, "--headless", "--path", str(ROOT), "--script", "res://tools/godot/balance_harness_runner.gd"]
    proc = subprocess.run(cmd, cwd=ROOT)
    return proc.returncode


if __name__ == "__main__":
    raise SystemExit(main())
