---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Clients

**Sole active client: Godot 4.7 typed GDScript in `Godot/hermetic-rifts/`.** ([0015-godot-only-close-web](../decisions/0015-godot-only-close-web.md))

The legacy Phaser 4 HTML5 client in `web/` is permanently closed and archived. Do not implement features, fix bugs, update catalog numbers, or sync assets from `web/`.

## Ownership

| Concern | Canon |
|---|---|
| Design, anti-idle, loop, combat | `knowledge/design/` |
| Balance, ids, skill effects, stages, obstacles | `Godot/hermetic-rifts/data/catalog/*.json` |
| Simulation (`tick(state, frames, dt)`) | `Godot/hermetic-rifts/src/sim/` |
| Renderer, shaders, camera, FX | `Godot/hermetic-rifts/src/view/` and `assets/shaders/` |
| HUD, menus, Desk, Archives, Crucible | `Godot/hermetic-rifts/scenes/ui/` + `src/ui/` |
| Display copy and localization | `Godot/hermetic-rifts/locale/en.csv` via `tr("KEY")` |
| Sprites and UI/env atlases | `Godot/hermetic-rifts/assets/sprites/` (source `.pxo` in `tools/pixelorama/`) |
| Audio playlists and SFX | `Godot/hermetic-rifts/assets/audio/` + `src/audio/game_audio.gd` |
| Persistence (records + settings) | `user://records.v1.json` and `user://settings.v1.json` |

Anti-idle ([design/anti-idle.md](../design/anti-idle.md)) and future contracts ([design/future.md](../design/future.md)) bind all work in `Godot/hermetic-rifts/`. Godot engineering conventions live in [godot.md](godot.md).
