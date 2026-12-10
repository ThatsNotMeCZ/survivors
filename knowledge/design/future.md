---
type: design
status: active
updated: 2026-12-10
tags: []
---

# Future platforms

Active development is exclusively Godot 4.7 in `Godot/hermetic-rifts/` ([0015-godot-only-close-web](../decisions/0015-godot-only-close-web.md)). Co-op, Steam Workshop, full gamepad polish, extra languages, and mobile wait for dedicated work that names them. Code that ships now must preserve the contracts below.

Anti-idle ([anti-idle.md](anti-idle.md)) still binds every platform: no auto-aim on primary for gamepad, touch, or additional co-op players.

## Localization (live contract, extra languages pending)

All Godot player-facing copy goes through `locale/*.csv` (`src/loc/loc.gd`) and `tr("KEY")` / `TranslationServer.translate`. Literal English in UI or sim is a bug.

CSV header is currently `keys,en` (`Godot/hermetic-rifts/locale/en.csv`). Additional language columns (`cs`, ...) and a language selector in Alchemist's Desk plug in later using the established key shapes:

| Domain | Key |
|---|---|
| Chrome (HUD, menus, Desk, Archives) | `ui.pause.title`, `ui.hall.commence` |
| Items | `item.{id}.name`, `item.{id}.lore` |
| Entities | `entity.{id}.title`, `entity.{id}.lore` |
| Survivors | `survivor.{id}.name`, `survivor.{id}.title`, `survivor.{id}.lore` |
| Skills | `skill.{id}.name`, `skill.{id}.lore` |
| Stages & Crucible | `stage.{id}.name`, `crucible.{id}.name` |

## Input and Gamepad

Gameplay reads canonical **actions** via `src/input/device_map.gd` -> `InputFrame` ([0013-input-actions](../decisions/0013-input-actions.md)), never raw scancodes inside `src/sim/`.

- **Live now:** Keyboard + mouse action mapping and full rebinding + persistence in Alchemist's Desk (`src/ui/desk.gd`, `user://settings.v1.json`).
- **Pending gamepad polish:** Right-stick vector aim in `device_map.gd`, last-device prompt glyph switching, controller rumble feedback, and gamepad hover/focus parity across all `Control` screens.

## Online co-op (post-v1)

Locked shape ([0011-coop-host-authority](../decisions/0011-coop-host-authority.md)): **2-4 players, one world, host authority**. Not local split-screen. Not lockstep. Placeholder: `Godot/hermetic-rifts/src/net/host_stub.gd`.

| Rule | Do now | Do not |
|---|---|---|
| Identity | `PlayerId` 0..3; vessels in an array | `Game.Player` singleton |
| Tick | `tick(state, frames, dt)` with `frames: Array[InputFrame]` | `Input.*` or node queries inside sim |
| Net | Host runs sim; clients send input; host sends state | `MultiplayerSynchronizer` on entities |
| Director | Threat vs all living players | Spawn-at-the-one-player |
| Pickups | Magnet per player | One shared vacuum |
| RNG | Sim-owned `SimRng` | `randi()` in view |
| Camera / HUD | Per local player, outside sim | Sim that knows a `Camera2D` |

Level-up pause behavior in co-op remains open (shared pause vs individual draft). v1 ticks an `Array[InputFrame]` of length 1.

## Steam Workshop (post-v1)

Contract ([0012-workshop-data-packs](../decisions/0012-workshop-data-packs.md)): `IModSource` (`Godot/hermetic-rifts/src/workshop/mod_source.gd`), local folder first, Steamworks later. Game scripts stay in the shipped binary.

Allowed in a pack: JSON catalog patches, sprites, `locale` CSV, audio, plus `mod.json` with `schemaVersion`. Reject `.gd`, `.cs`, `.dll`, `.so`, and `.dylib` from Workshop packs (already enforced in `mod_source.gd`). Do not add a Steamworks dependency until a Steam build exists.

## Mobile (post-Steam)

Not v1 ([0014-mobile-after-steam](../decisions/0014-mobile-after-steam.md)). Godot UI uses `Control` anchors and safe-area margins (`DisplayServer.get_display_safe_area()`). Touch will plug in as an `InputMap` device (virtual move + aim stick). Verb A stays player-aimed on touch; never add auto-fire on primary.
