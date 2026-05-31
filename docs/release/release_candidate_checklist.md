# Release Candidate Checklist (Phase 8)

## Scope

- DCD-US-081 to DCD-US-090
- DCD-PS-082, DCD-PS-085, DCD-PS-086, DCD-PS-087, DCD-PS-088, DCD-PS-089, DCD-PS-090

## Automated Gates

- Content schema validation: tools/python/validate_content_schemas.py
- Content integrity lint: tools/python/lint_content_integrity.py
- Asset manifest check: tools/python/validate_asset_manifest.py
- Packaging validation: tools/python/validate_packaging.py
- Contract freeze check: tools/python/freeze_contracts.py --check
- Replay smoke: tools/godot/replay_smoke_runner.gd
- Codec matrix smoke: tools/godot/codec_matrix_runner.gd
- Replay catalog generation: tools/godot/replay_catalog_runner.gd
- Release seed parity: tools/godot/release_seed_parity_runner.gd
- Save corruption resilience: tools/godot/save_corruption_runner.gd
- Pre-release soak harness: tools/python/pre_release_soak.py

## Outputs

- artifacts/ci_phase_summary.md
- artifacts/replay_smoke_report.json
- artifacts/codec_matrix_report.json
- artifacts/replay_catalog_report.json
- artifacts/release_seed_parity_report.json
- artifacts/save_corruption_report.json
- artifacts/release_checklist_report.json
- artifacts/pre_release_soak_report.json
- docs/release/contracts_freeze.json
- docs/release/asset_manifest.json
