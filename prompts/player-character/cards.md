# player-character cards.md

This index contains canonical card prompt documents for selected classes.

## Card Data Structure

- required keys: `id`, `name`, `cardType`, `arcanaCost`, `tags`, `effects`
- optional keys present in this project: `targetMode`, `text`

## Card Image MCP Endpoint

- endpoint: POST /v2/create-image-pixen
- endpoint params:
```json
{
  "description": "<prompt>",
  "detail": "highly detailed",
  "image_size": {"width": 128, "height": 128},
  "view": "side",
  "direction": "south-west",
  "outline": "single color black outline",
  "no_background": true,
  "seed": 0
}
```

## Ability Animation MCP Endpoint

- endpoint: POST /animate-with-text-v3
- endpoint params:
```json
{
  "first_frame": {"type": "base64", "base64": "<effect_sprite_base64>", "format": "png"},
  "action": "<animation_action>",
  "frame_count": 8,
  "no_background": true,
  "seed": 0
}
```

## All Cards

### Chrome Strike

- class_slug: chrome-vanguard
- card_id: CYBER_CHROME_STRIKE
- file: chrome-vanguard/cards/chrome-strike.md

### Fury Overload

- class_slug: chrome-vanguard
- card_id: OVERCLOCKED_SWING
- file: chrome-vanguard/cards/fury-overload.md

### Harmonic Firewall

- class_slug: chrome-vanguard
- card_id: CYBER_HARMONIC_FIREWALL
- file: chrome-vanguard/cards/harmonic-firewall.md

### Reboot Shield

- class_slug: chrome-vanguard
- card_id: THERMAL_VENTING
- file: chrome-vanguard/cards/reboot-shield.md

### Signal Jam

- class_slug: chrome-vanguard
- card_id: CYBER_SIGNAL_JAM
- file: chrome-vanguard/cards/signal-jam.md

### Null Thread

- class_slug: ghostwire-threadblade
- card_id: WEAVER_NULL_THREAD
- file: ghostwire-threadblade/cards/null-thread.md

### Rootkit Virus

- class_slug: ghostwire-threadblade
- card_id: MALICIOUS_SCRIPT
- file: ghostwire-threadblade/cards/rootkit-virus.md

### Spike Thread

- class_slug: ghostwire-threadblade
- card_id: WEAVER_SPIKE_THREAD
- file: ghostwire-threadblade/cards/spike-thread.md

### Weave Barrier

- class_slug: ghostwire-threadblade
- card_id: WEAVER_WEAVE_BARRIER
- file: ghostwire-threadblade/cards/weave-barrier.md

