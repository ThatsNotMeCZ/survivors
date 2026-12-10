---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Sprites

Canonical sprite assets live in `Godot/hermetic-rifts/assets/sprites/`. Authored Pixelorama source files live in `tools/pixelorama/`. Export/publish via Pixelorama MCP and `tools/pixelorama/publish-sprite.sh` ([pixelorama-mcp.md](pixelorama-mcp.md)).

## Layout (`Godot/hermetic-rifts/assets/sprites/`)

| Path | Role |
|---|---|
| `entities/{id}.png` | Vessel / enemy spritesheet. Id matches `survivors.json` or `entities.json`. |
| `entities/{id}.json` | Optional compact animation sidecar (`frameWidth` / `frameHeight` / `anims` with per-clip `frameRate`). |
| `items/{id}.png` | Authored HUD / level-up item icon (24px). Id matches `items.json`. |
| `skills/{id}.png` | Authored HUD / Hall skill icon (all 32 catalog skill ids present). Source batch: `tools/pixelorama/skills_batch.pxo`. |
| `ui/atlas.png` + `ui/atlas.json` | Shared UI chrome atlas (`logo`, `btn-plaque`, `btn-cta`, `desk-tab`, `desk-check-off`/`on`, 20 `icon-*` glyphs, `hall-banner`, `parchment-panel`, `pause-tablet`, `pause-inventory`, `hud-*`, `card-{rarity}`, `portrait-*`). Baked to `assets/ui/*.tres` via `src/tools/bake_ui_atlas.gd`. |
| `env/atlas.png` + `env/atlas.json` | Packed biome tiles, pillars, hazards, volatiles, circles, portals, and ambient specks (`128` frames across all 7 chambers). |
| `fx/` | Optional VFX stills (`fx-{id}` facing `+X`). |
| `generated/items/` | Staged/generated 24px item icons (`px-item-*.png`) pending authored Pixelorama replacement. |
| `generated/enemies/` | Staged/generated enemy sheets (`rift-guardian.png`) pending authored Pixelorama replacement. |
| `generated/env/` | Standalone arena landmarks (`arena-rim-curved.png`, `arena-rim-strip.png`, `env-vent-grate.png`, `mercury-geode.png`, `obelisk-essence.png`, `obelisk-reliquary.png`, `obelisk-blood.png`, `obelisk-mask.png`, `rift-pillar.png`, `rift-seal-anchor.png`). |
| `generated/pickups/` | Arena pickups (`xp-drop-small.png`, `xp-drop-medium.png`, `xp-cluster-gold.png`, `essence-crystal.png`, `relic-pickup.png`, `treatise-scroll.png`). |

Do not put biome names in entity filenames; a distinct enemy look gets its own catalog id.

## Entity sheets and compact sidecars

Horizontal strip of equal frames. Default if an entity PNG has no sidecar:
- `frameWidth` = `frameHeight` = image height (square cells)
- `idle` = frame 0
- `walk` = all frames at 8 fps, looping (when > 1 cell)

Canonical sidecar is compact JSON with per-clip `frameRate` (`repeat: -1` for loops, `0` for one-shots like `dead` or `attack-*`, optional per-frame `durations` in ms):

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

Boss `ai.attacks[].anim` keys must exist on the boss sheet (`attack-fan`, `attack-meteor`, `summon`, `attack-bolt`, etc.), falling back to `attack`, then `idle`. One-shot attack clips play once per windup and hold their last frame until the attack state ends. Walk playback speed scales proportionally with actual movement speed (`currentSpeed / baseSpeed`).

## UI Atlas (`assets/sprites/ui/atlas.png` + `atlas.json`)

Source project: `tools/pixelorama/gui_agent.pxo`. After MCP `save_project` + `export_image` -> `tools/pixelorama/export/gui_agent.png`:

```bash
python3 tools/pixelorama/pack_ui_atlas_from_gui.py
godot --headless --path Godot/hermetic-rifts -s res://src/tools/bake_ui_atlas.gd
```

Supports 3-state buttons (`idle`, `hover`, `active` or `strip-v`/`strip-h`) and 9-slice (`nineSlice.margins` + `nineSlice.expandable`).

## Environment Atlas (`assets/sprites/env/atlas.png` + `atlas.json`)

Covers base tiles (`{theme}-tile-0..3`), rune tiles (`{theme}-tile-rune-0..3`, ~12.5%), borders, pillars (`{theme}-pillar`), hazards (`{theme}-hazard-0..1` fed into `env_hazard.gdshader`), volatiles (`{theme}-volatile`), Transmutation Circles (`{theme}-circle`), and Rifts (`{theme}-portal`), plus biome props (`furnace`, `copper-coil`, `alchemical-trellis`, `astral-obelisk`, `philosophers-column`, etc.). `FloorStamp.build_chunks` darkens floor tiles per biome (`_darken_floor_color`); walls, borders, and pillars stay undarkened.

Siphon obelisks (`generated/env/obelisk-*.png`, `64×96`) use feet origin so they read taller than vessels (`32×48`).

## Production (Pixelorama MCP)

1. Generate/edit art in batch via local Python + Pillow -> `import_image` / `import_spritesheet`, one `eval_gdscript`, or one `draw_pixels_fast` pass ([mcp.md](mcp.md), [pixelorama-mcp.md](pixelorama-mcp.md)). Keep `{id}.pxo` under `tools/pixelorama/`.
2. Final QA `capture_canvas_image`, then `save_project` + `export_image` -> `tools/pixelorama/export/`.
3. Run `./tools/pixelorama/publish-sprite.sh <kind> <id>` to copy directly into `Godot/hermetic-rifts/assets/sprites/`.
