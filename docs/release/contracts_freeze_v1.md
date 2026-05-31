# Contracts Freeze v1

This document marks the current frozen persistence and content contract baseline.

## Frozen codec contracts

- src/core/combat/replay_codec.gd
- src/core/combat/combat_snapshot_codec.gd
- src/game/run_save_codec.gd

## Frozen content schemas

- docs/schemas/card.schema.json
- docs/schemas/enemy.schema.json
- docs/schemas/boss.schema.json

## Regeneration

Run:

- python tools/python/freeze_contracts.py
- python tools/python/build_asset_manifest.py

Then validate:

- python tools/python/freeze_contracts.py --check
- python tools/python/validate_asset_manifest.py
