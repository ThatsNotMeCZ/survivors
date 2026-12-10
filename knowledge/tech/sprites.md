---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Sprites

Drop finished art into `web/public/sprites/`. Vite rewrites `manifest.json` on `dev` / `build` by scanning folders. Missing entity sheets fall back to procedural canvases in `web/src/view/procedural-pixel-art.ts`.

## Layout

| Path | Role |
|---|---|
| `entities/{id}.png` | Vessel / enemy spritesheet. Id matches `survivors.json` or `entities.json`. |
| `entities/{id}.json` | Optional sidecar. Canonical form is compact anims (`frameWidth` / `frameHeight` / `anims` with per-clip `frameRate`). Pixelorama / Aseprite JSON still parse as a drop-in fallback. Skip if frames are square and idle is frame 0. |
| `items/{id}.png` | HUD / level-up icon (24px). Id matches `items.json`. |
| `skills/{id}.png` | HUD / hall icon (24px new batch / 32x29 legacy; all 32 catalog skill ids present in Godot). Source batch: `tools/pixelorama/skills_batch.pxo`. |
| `ui/atlas.png` + `ui/atlas.json` | Shared HUD / menu texture atlas (`logo`, `btn-plaque`, `btn-cta` 141x84 / 141x124 hover, `desk-tab` 110x36 x 3 states, `desk-check-off`/`desk-check-on` 24x24, 20 `icon-*` 24x24 glyphs, `hall-banner`, `parchment-panel`, `pause-tablet`, `pause-inventory`, `hud-objective`, `hud-timer` 243x158, `hud-flask`, `hud-skill-dock`, `hud-inventory`, `card-{rarity}`, `portrait-{id}`). Supports 3-state buttons (`idle`, `hover`, `active`) and 9-slice (`nineSlice.margins` + `nineSlice.expandable`). |
| `env/` | Future authored stage blocks (not random tile stamps). |
| `fx/` | Optional VFX stills. Id matches a skill, a biome spit, or a sim FX kind (`hit`, `dash`, …). |
| `generated/pickups/` | Godot arena drops (`xp-drop-*`, `essence-crystal`, `treatise-scroll` 16×16 lore parchment). |

Do not put biome in the filename. The same Homunculus / mite ships in Cinder, Rime, and Glacial. A different look is a new catalog id with its own sheet.

## Entity sheets

Horizontal strip of equal frames. Phaser loads `entity-{id}` via `load.spritesheet`. Default if the PNG has no sidecar:

- `frameWidth` = `frameHeight` = image height (square cells)
- `idle` = frame 0
- `walk` = every frame at 8 fps, looping (only if there is more than one cell)

Canonical sidecar is compact JSON. Set `frameRate` per anim (`idle` vs `walk` vs `attack-*`) independently. `repeat` is `-1` (loop) for idle/walk and `0` (one-shot) for attacks. Optional `durations` (ms per frame) for uneven timing. Main menu / Hall idle reads that sidecar (not a stale baked rate). Vite also bakes this into `manifest.json` for the arena.

Compact example:

```json
{
  "frameWidth": 32,
  "frameHeight": 48,
  "anims": {
    "idle": { "frames": [3, 4], "frameRate": 1, "repeat": -1 },
    "walk": { "frames": [0, 1, 2], "frameRate": 6, "repeat": -1 },
    "dead": { "frames": [9], "frameRate": 1, "repeat": 0 },
    "attack-fan": { "frames": [5, 6, 7, 8], "durations": [60, 60, 140, 80], "frameRate": 10, "repeat": 0 }
  }
}
```

Pixelorama / Aseprite remain a drop-in fallback (project JSON with `size_x` / `size_y` / `fps` / `tags`, or spritesheet JSON with `meta.frameTags`). Pixelorama tags are 1-based; Aseprite tags are 0-based. Prefer converting the sidecar to compact so each clip has its own `frameRate`. Authored Pixelorama projects stay in `tools/pixelorama/`. Agent drawing goes through Pixelorama MCP ([pixelorama-mcp.md](pixelorama-mcp.md)); publish with `tools/pixelorama/publish-sprite.sh`.

**UI atlas source:** `tools/pixelorama/gui_agent.pxo` (4000×3000 layout; shipped `ui/atlas.png` is the top-left crop to atlas.json extent, currently **1203×1740**). `hud-timer` run panel lives at **(960, 620) 243×158**. After MCP `save_project` + `export_image` → `tools/pixelorama/export/gui_agent.png`, run `python3 tools/pixelorama/pack_ui_atlas_from_gui.py`.

Arena `flipX` for left. Player, elites, and bosses are Phaser Sprites (`playEntity`). Fodder uses one `SpriteGPULayer` per entity id; walk frames run on the GPU (`setAnimations`). Non-square frames keep their native size; square vessel sheets still display at 40.

Boss catalog `ai.attacks[].anim` keys must exist on the sheet (`attack-fan`, `attack-meteor`, `summon`, `attack-bolt`, …). Missing clips fall back to `attack`, then `idle`. Every moving boss needs a `walk` clip; reuse idle frames if the sheet has no distinct stride. Cinder Heart / Frost Sovereign / Frost Emperor play `walk` while moving and the attack clip while winding up. One-shot clips (`repeat: 0`) play once per windup and hold the last frame until the attack state ends — do not sample them from global `runTime` (that loops a 2-frame clip twice during a 0.6s windup).

Walk animation playback speed is dynamically linked to real movement speed (`speedRatio = currentSpeed / baseSpeed`):
- Player walk animation and vertical step bobbing scale proportionally with `speedRatio` (reflecting buffs, items like Goat Hoof, or hazard/slow debuffs).
- Elites and bosses scale `sprite.anims.timeScale = speedRatio` when moving and transition to `idle` when stationary, rooted, or dying.
- Fodder on `SpriteGPULayer` scales GPU member cycle `duration = baseDuration / speedRatio`; stationary/rooted/corpse members set `animation = undefined` and show static frame 0.

Procedural fallback sizes: vessel 40, mite 24, spitter 28, elite 40, boss 64, icons 24.

## UI Atlas (`web/public/sprites/ui/atlas.png` + `atlas.json`)

UI elements are loaded from a single texture atlas (`web/public/sprites/ui/atlas.png` + `web/public/sprites/ui/atlas.json`) into `manifest.uiAtlas`. Godot does not fork the sheets; it bakes `AtlasTexture.tres` / `StyleBoxTexture.tres` under `Godot/hermetic-rifts/assets/ui/` from the same JSON (`src/tools/bake_ui_atlas.gd`).
- **Static elements** (`logo`, `hud-flask`, etc.) define `{ "x", "y", "w", "h" }`.
- **Buttons** (`btn-plaque`, `btn-cta`, etc.) define 3 states (`idle`, `hover`, `active`) either via `states: { idle, hover, active }` or `states: "strip-v"` / `"strip-h"`.
- **9-slice elements** include `nineSlice` with both `margins` (`{ top, right, bottom, left }`) and `expandable` (`{ x, y, w, h }` inner stretch region), rendered via CSS `border-image` so corners stay pixel-sharp at any element size.

## FX stills

Arena loads `manifest.fx` as `fx-{id}` images. Missing PNG keeps the old procedural path (8px `px-bolt-*`, GPU sparks).

Authored FX is drawn **facing +X**. Projectiles rotate with `atan2(vy, vx)` and display at native pixel size (current sheets 32×29). Do not squash or tint an authored shot — the PNG already tells the skill apart.

| Stem | Used for |
|---|---|
| `bolt` / `skill-aether-pierce` / `skill-censer-lob` / `skill-condemn-tether` | Player projectiles (flags pierce / impact / tether) |
| `cinder-spit` / `frost-spit` | Enemy bolts by biome |
| `skill-brimstone-line` / `skill-crucible-cull` | Zone overlay (Graphics telegraph stays) |
| `dash` | `FX_DASH` (Ash Step shares this unless `fx/dash-ash-step.png` exists) |
| `hit` / `hurt` / `death` / `muzzle` / `gem` / `noxious-pop` | Matching `FX_*` stills; GPU sparks only if the PNG is missing |

`reduceVfx` skips stills and spark bursts. No additive blend on the projectile pool.

## Environment Atlas (`web/public/sprites/env/atlas.png` + `atlas.json`)

Environment art can be authored either via a shared texture atlas (`web/public/sprites/env/atlas.png` + `web/public/sprites/env/atlas.json`) or standalone files in `web/public/sprites/env/{id}.png`.

If a frame has `{ "w": 0, "h": 0 }` or is omitted, the game automatically uses the procedural fallback in `web/src/view/procedural-pixel-art.ts`.

Themes map per stage: `cinder` (`cinder-yard`), `rime` (`rime-dock`), `glacial` (`glacial-tomb`). Glacial automatically falls back to `rime` if a `glacial-*` prop is missing from the atlas before falling back to procedural.

### Frame keys & recommended dimensions:
- **Floor tiles** (`64×64 px` in atlas, rendered at native `64×64 px` in the arena):
  - Base tiles: `{theme}-tile-0`, `{theme}-tile-1`, `{theme}-tile-2`, `{theme}-tile-3` (variant 0 serves as fallback).
  - Rune tiles: `{theme}-tile-rune-0`, `{theme}-tile-rune-1`, `{theme}-tile-rune-2`, `{theme}-tile-rune-3` (scattered ~12.5% as occult accents).
- **Arena borders (6 pieces)**:
  - Horizontal edges: `{theme}-border-h-0`, `{theme}-border-h-1` (`64×16 px` or `64×32 px` or `64×64 px`).
  - Vertical edges: `{theme}-border-v-0`, `{theme}-border-v-1` (`16×64 px` or `32×64 px` or `64×64 px`).
  - Corners: `{theme}-border-corner-top` (TL & TR), `{theme}-border-corner-bottom` (BL & BR) (`16×16 px` or `32×32 px` or `64×64 px`).
- **Pillars** (`radius: 28` -> `64×64 px` or `104×104 px`): `{theme}-pillar` (`cinder-pillar`, `rime-pillar`, `glacial-pillar`). Draw with feet origin so the collision circle sits on the sprite base; y-sort with the vessel.
- **Hazards** (`radius: 68` -> `64×64 px` or `128×128 px`): `{theme}-hazard-0`, `{theme}-hazard-1` (frame 1 falls back to frame 0). Web feathers those frames into `env-blended-*` canvases and overlays `env-hazard-shader.ts`. Godot blits the same frames via `UiAtlas.env_image` and runs `env_hazard.gdshader` on the sprite (radial feather + Bayer rim, liquid-only bubble overlay).
- **Volatiles** (`radius: 14` -> `32×32 px` or `24×24 px`): `{theme}-volatile` (`cinder-volatile`, `rime-volatile`, `glacial-volatile`).
- **Objectives**: `{theme}-circle` (Transmutation Circle, `160×160 px` or `320×320 px`), `{theme}-portal` (The Rift, `96×96 px` or `140×140 px`).
- **Siphon obelisks** (Godot standalone `generated/env/`, `radius: 20`): `obelisk-essence`, `obelisk-reliquary`, `obelisk-blood`, plus `obelisk-mask` for the state shader. **64×96 px** so they read taller than the vessel (32–48). Feet origin; collision disc matches the ~40 px painted plinth, not the empty canvas.
- **Ambient specks** (`8×8 px` / `16×16 px`): `ambient-ash`, `ambient-ember`, `ambient-snow`, `ambient-mist`.

## Production (Pixelorama MCP)

1. Generate/edit art in batch via local Python + Pillow → `import_image` / `import_spritesheet`, one `eval_gdscript`, or one `draw_pixels_fast` pass ([mcp.md](mcp.md), [pixelorama-mcp.md](pixelorama-mcp.md)). Keep `{id}.pxo` under `tools/pixelorama/`.
2. Final QA `capture_canvas_image`, then `save_project` + `export_image` → `tools/pixelorama/export/`.
3. `./tools/pixelorama/publish-sprite.sh entity {id}` copies into `web/public/sprites/` (compact sidecar for entities) and runs `tools/sync-godot-content`.
4. Restart `bun run dev` if the web client is running (manifest watcher). Godot picks up the synced copy.

## Do

Drop a PNG, restart `bun run dev` (or let the watcher rewrite the manifest).

## Don't

Generate art in-repo. Keep `_ref` / `_in` / `_raw` / Comfy. Atlas packs (use a spritesheet). Hue-shift one enemy into another biome — add a catalog row instead.
