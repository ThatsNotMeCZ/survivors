---
type: decision
id: "0015"
date: 2026-12-10
status: accepted
updated: 2026-12-10
tags: [clients, godot]
supersedes: "0007, 0008"
superseded_by:
---

# Close Phaser web client; Godot is the sole client

## Context

The Phaser 4 HTML5 demo in `web/` originally served as the itch.io build while `Godot/hermetic-rifts/` matured. Maintaining two clients and syncing catalogs, sprites, and audio from `web/` into Godot created drift and blocked Godot-only features.

## Decision

Permanently close and archive the Phaser HTML5 web client (`web/`). All active implementation, catalog data, sprites, audio, localization, and releases target Godot 4.7 typed GDScript in `Godot/hermetic-rifts/` exclusively. Do not edit `web/` or run `tools/sync-godot-content` to copy from `web/` into Godot.

Owner: [clients.md](../tech/clients.md), [stack.md](../tech/stack.md).

## Consequences

- `Godot/hermetic-rifts/` is the single source of truth for code, `data/catalog/*.json`, `assets/sprites/`, and `assets/audio/`.
- `web/` remains in the repository as frozen historical reference only (`web/AGENTS.md` marked closed).
- itch.io / GX.games / Kongregate Phaser release docs are archived.
- Pixelorama art publish scripts write directly into `Godot/hermetic-rifts/assets/sprites/`.

## Alternatives considered

- **Keep `web/` opt-in alongside Godot.** Rejected. The web demo is closed and no further Phaser changes will be made.
- **Delete `web/` from git.** Rejected for now to preserve historical prototype code and assets reference.
