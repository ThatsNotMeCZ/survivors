---
type: design
status: active
updated: 2026-12-10
tags: [backlog]
---

# Implementation backlog

Active implementation backlog and technical specs for **Hermetic Rifts** (`Godot/hermetic-rifts/`). Follow [AGENTS.md](AGENTS.md) and [tech/godot.md](tech/godot.md) when picking up any item.

## Active Godot v1 backlog

### 1. Vessel sprite rework (WIP): `flagellant` and `astromancer`

Both vessels currently ship with WIP `32×32` sheets and have no authored `.pxo` source in `tools/pixelorama/`:
- `Godot/hermetic-rifts/assets/sprites/entities/flagellant.png` (+ `.json`)
- `Godot/hermetic-rifts/assets/sprites/entities/astromancer.png` (+ `.json`)

**Target spec:**
- Rework both vessels in Pixelorama (`tools/pixelorama/flagellant.pxo`, `tools/pixelorama/astromancer.pxo`) using Resurrect 64 + `#000000` only ([tech/pixelorama-mcp.md](tech/pixelorama-mcp.md), [design/style.md](design/style.md)).
- Match vessel proportions and silhouette hierarchy against Homunculus (`32×48` frame size so vessels read taller than 24-28px fodder).
- Export compact sidecars with distinct `idle`, `walk`, `attack`, and `dead` clips and publish directly via `./tools/pixelorama/publish-sprite.sh entity <id>`.
- Verify in The Hall (animated preview + vessel portraits if applicable) and in-run (`tests/qa_suite.gd`).

### 2. Boss `voltaic-regent` sprite + behavior rework & `voltaic-spire` behavior fix

**Current state:**
- `Godot/hermetic-rifts/assets/sprites/entities/voltaic-regent.png` (+ `.json`) is `48×48` (below the `64×64` boss standard) and reuses frames `[4, 5]` across all attack clips (`attack`, `attack-bolt`, `attack-chain`, `attack-ring`, `attack-dash`, `summon`), lacking a distinct `attack-pulse` clip referenced by `ring_wave` in `data/catalog/entities.json`.
- `Godot/hermetic-rifts/assets/sprites/entities/voltaic-spire.png` (+ `.json`) is `24×32` (`idle` only).
- **Root-cause physics/collision bug in `Godot/hermetic-rifts/src/sim/sim_separation.gd`:** `_enemy_pairs` only locks `share = 0.0` for `ROLE_BOSS` vs non-bosses, and `_player_enemies` splits separation `0.35 / 0.65` against non-bosses. Stationary constructs (`ai.type == "spire"`, `speed: 0`) are therefore shoved across the arena by fodder, elites, bosses, and the player instead of staying anchored where planted.

**Target spec:**
- **Art:** Rework `voltaic-regent` (and `voltaic-spire` if needed to match) in Pixelorama (`tools/pixelorama/voltaic-regent.pxo`) at boss scale (`64×64`, Resurrect 64 + `#000000`) with distinct clips matching `entities.json` (`idle`, `walk`, `attack`, `attack-bolt`, `attack-pulse`, `summon`, `dead`). Publish via `publish-sprite.sh`.
- **Voltaic Spire behavior (`src/sim/sim_separation.gd`, `src/sim/sim_enemies_step.gd`, `src/sim/sim_boss.gd`):**
  - Anchor `ai.type == "spire"` as immovable constructs: set separation `share = 0.0` in `_enemy_pairs` and `_player_enemies` (other actors push out around the spire; two spires do not move each other), and exempt spires from knockback impulses.
  - Review spire lifetime/placement/tether readability and telegraphing (including interaction with `voltaic-regent` and `arch-alchemist` `chain_anchor` attacks).
- **Voltaic Regent behavior (`data/catalog/entities.json`, `src/sim/sim_boss.gd`):**
  - Rework `voltaic-regent` attack kit, pacing, and telegraphing (`bolt`, `chain_anchor`, `ring_wave`, `dash_slam`) so its fight identity in Fulmination Foundry reads clearly and pairs cleanly with immovable `voltaic-spire` pylons.
- **Verification:** Add regression coverage in `Godot/hermetic-rifts/tests/qa_suite.gd` asserting `voltaic-spire` position remains fixed under enemy/player/boss overlap and knockback, and verify `loop_smoke.gd` + `qa_suite.gd` pass.

### 3. Missing and placeholder sprites (Pixelorama pipeline)

- **Missing completely:**
  - Boss `arch-alchemist` spritesheet (`Godot/hermetic-rifts/assets/sprites/entities/arch-alchemist.png` + `.json`).
  - Item `philosophers-catalyst` icon (`Godot/hermetic-rifts/assets/sprites/items/philosophers-catalyst.png`).
- **Replace generated placeholders with authored Pixelorama art:**
  - Mini-boss `rift-guardian` (`assets/sprites/generated/enemies/rift-guardian.png` -> `assets/sprites/entities/rift-guardian.png` + `.json`).
  - 12 item icons in `assets/sprites/generated/items/px-item-*.png` (`alchemists-loupe`, `ashen-bellows`, `fulminate-pinch`, `homunculus-sting`, `janus-scale`, `leyden-coil`, `lodestone-seal`, `phosphor-gland`, `quicksilver-caltrops`, `sanguine-lancet`, `serrated-stylus`, `unstable-retort`) -> `assets/sprites/items/{id}.png`.
- **Future environment blocks:** Replace or supplement tile stamps with authored `env/` blocks where needed ([tech/sprites.md](tech/sprites.md)).

### 4. Missing music playlists and final SFX

- **Missing chamber playlists** under `Godot/hermetic-rifts/assets/audio/music/maps/`:
  - `fulmination-foundry/`, `putrid-conservatory/`, `aether-vault/`, `prima-materia-core/`.
- **Missing boss playlists** under `Godot/hermetic-rifts/assets/audio/music/boss/` *(currently falling back to hashed existing boss folders in `src/audio/game_audio.gd`)*:
  - `viridian-alchemist/`, `voltaic-regent/`, `arch-alchemist/`.
- **SFX polish:** Replace remaining Kenney CC0 placeholder clips with final bespoke SFX ([tech/audio.md](tech/audio.md)).

### 5. Production run timing (~15-20 min)

- Tune compressed playtest chamber clocks in `Godot/hermetic-rifts/data/catalog/loop.json` (`firstEliteAt`, `teleporterHold`, `director`, `difficulty`) toward full ~15-20 minute pacing (~5-6 min/chamber, ~60s hold) while keeping `loop_smoke.gd` and `qa_suite.gd` passing.

### 6. Full gamepad support

- Implement right-stick aim vector in `Godot/hermetic-rifts/src/input/device_map.gd` ([design/future.md](design/future.md)).
- Add last-used input device detection and prompt glyph swapping (keyboard/mouse vs gamepad).
- Add controller rumble hooks and complete gamepad focus/hover parity across all `Control` menus.

### 7. Additional localization languages

- Add non-English translation columns (`cs`, etc.) to `Godot/hermetic-rifts/locale/en.csv` and wire a language selector in Alchemist's Desk (`src/ui/desk.gd`).

### 8. Desktop / Steam distribution

- Add a Linux / Steam Deck export preset to `Godot/hermetic-rifts/export_presets.cfg` alongside existing `Windows Desktop` and `macOS` presets.
- Configure export templates, binary signing, and Steam App ID integration when ready for release.

### 9. Optional: `notebooklm/` reference sync

- Update the snapshot files in `notebooklm/` (currently dated `2026-11-17`) if those briefs are still used for external design consultations.

---

## Post-v1 roadmap

Contracts preserved in the current codebase; details live in [design/future.md](design/future.md):
- **Online co-op (2-4 players, host authority):** replace `src/net/host_stub.gd`, expand `PlayerId 0..3` across sim/view/HUD, and settle level-up pause behavior ([0011-coop-host-authority](decisions/0011-coop-host-authority.md)).
- **Steam Workshop (data-only packs):** implement `src/workshop/mod_source.gd` (`IModSource` local folder first, then Steamworks; `.gd`/`.cs`/native libs remain rejected) ([0012-workshop-data-packs](decisions/0012-workshop-data-packs.md)).
- **Mobile (post-Steam):** virtual move + aim stick on `InputMap` (verb A stays player-aimed), safe-area UI layout, and Android export ([0014-mobile-after-steam](decisions/0014-mobile-after-steam.md)).
