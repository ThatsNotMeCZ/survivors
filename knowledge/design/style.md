---
type: design
status: active
updated: 2026-12-10
tags: []
---

# Style

Chunky **32px** pixel art, vessels taller than basic fodder (mite 24 / spitter 28). Square fallback sheets display at 40px; authored sheets keep native frame size (Homunculus 32×48). Siphon obelisks are **64×96** landmarks, taller than the vessel. Silhouette over detail. Arena camera `viewZoom` is `2.2` (`Godot/hermetic-rifts/data/catalog/world.json`) so that scale reads cleanly at 1080p.

## Godot UI and typography

All menus, HUD, pause, level-up, Archives, Desk, and recap screens are Godot `Control` scenes under `Godot/hermetic-rifts/scenes/ui/` using Dark Hermetic tokens (`UiAtlas` constants: tarnished brass, ember, mercury, parchment, ink).

- **Fonts:** **BillJilly** for display titles (`>= 18px`, grayscale AA) and dark-chrome UI labels (`body_font`, grayscale AA, no drop shadow); **Source Sans 3 600** for parchment / dark-ink reading copy (`apply_ink_label` on Alchemist's Desk, Hall dossier, and Archives). Minimum size `13px`.
- **Viewport & stretch:** World renders in a 1920×1080 `SubViewport` (`WorldHost` nearest-fill with pixel snap). Overlay UI sits in a `CanvasLayer` sibling on the root window (`canvas_items` / `expand` / `fractional` stretch so font oversampling re-rasterizes glyphs crisply at window size).
- **Atlas chrome:** Static textures, 9-slice frames (`btn-plaque`, `btn-cta`, `desk-tab`, `parchment-panel`, `hud-*`, `card-*`), and 24×24 `icon-*` sprites come from `assets/sprites/ui/atlas.png` + `atlas.json`, baked into `assets/ui/*.tres` by `src/tools/bake_ui_atlas.gd`. Avoid unsupported Unicode glyphs in labels; mount `UiAtlas.make_icon`. Every `btn-cta` plaque (`main_menu`, `hall`, `recap`) is at least 84px tall (`92px` for two-line Commence, `84px` for Run Again).
- **Archives grid:** Bestiary and Reliquary use fixed **112×148** tiles (64px art, 8px gap); resizing changes column count, not tile size.
- **Cursor:** Authored OS cursor (`cursor_pointer` in menus, `cursor_aim` / `cursor_aim_active` during active play). No world-space reticle or orbiting weapon sprite around the player.
- **Backdrop shaders:** Main menu uses `cinder_circle.gdshader` (~6.5s breathing wave on the Transmutation Circle). The Hall uses `hall_backdrop.gdshader` (dark cosmic violet depth, domain-warped aetheric smoke, light cone, perspective-squashed transmutation seal centered on vessel feet, and rising embers that dim when a vessel is sealed).

## Palette and authored sprites

Art palette is **Resurrect 64 + `#000000`** (`tools/pixelorama/resurrect-64.pal`). Authored PNGs live in `Godot/hermetic-rifts/assets/sprites/` ([sprites.md](../tech/sprites.md)). Entity bodies are spritesheets keyed by catalog id, never by biome.

## Arena rendering and shaders

- **Floor & Rim:** Circular arena (`arenaRadius: 2500`, `arenaRimThickness: 24`). Floor stamps cached `1024×1024` `FloorStamp.build_chunks` tiles using `4×` 64px base tiles per biome + ~12.5% rune accents, darkened per biome (`FloorStamp._darken_floor_color`) so entities, pickups, and hazards remain readable. Borders and `arena-rim-curved` / `arena-rim-strip` stay undarkened.
- **Pillars & Y-sort:** Props use a feet origin (`(frameH - radius) / frameH`) and `WorldRoot.y_sort_enabled` so standing north of a pillar occludes the vessel behind the shaft.
- **Environment hazards:** `UiAtlas.env_image("{theme}-hazard-*")` scaled to `radius * 2` and rendered with `env_hazard.gdshader` (radial + 4×4 Bayer feather rim + liquid-only flow/bubble overlay in Resurrect 64 lava/acid/ice ramps).
- **Pixel shader suite (`assets/shaders/fx_pixel.gdshaderinc`):** Shares `FX_CELL_PX = 2.0` world-pixel snapping, binary 4×4 Bayer dither cuts, 5-stop Resurrect 64 ramps (`lut_sample`), and dither-erosion fadeouts:
  - `vent_erupt.gdshader` (fissure telegraph + upward eruption plume, zero camera shake)
  - `hazard_pool.gdshader` + `boss_geyser.gdshader` (boss telegraphs, puddles, frost prisons, cones, pillar-shadowed Absolute Zero Pulse, geyser splashes)
  - `cleave_slash.gdshader` (cleaver windup fissures + impact crater and parabolic debris)
  - `miasma_pool.gdshader` (acid, burn trail, frozen patch, and smoke cloud surfaces)
  - `boss_shockwave.gdshader`, `skill_impact.gdshader`, `brimstone_line.gdshader`, `boss_laser.gdshader`, `tether.gdshader`
  - `circle_cracks.gdshader` (7 arena-wide guiding fissures pulsing toward the Transmutation Circle and open Rifts)
  - `boss_emerge.gdshader`, `rift_seal_tether.gdshader`, `obelisk_state.gdshader`, `portal_vortex.gdshader`, `volatile_explode.gdshader`, `entity_death.gdshader`
  - `ambient_biome.gdshader` (camera-space ash/ember/snow/mist specks)

## Elites

Elites scale up slightly and render their active affix via shaders (`elite_outline.gdshader` / `elite_affix.gdshader`):
- **Shielder:** 1px azure outline (`#4d9be6` / `#8fd3ff` active, `#484a77` broken) matching regenerating Aether Shield state.
- **Noxious:** Caustic viridian animated overlay (`#1ebc73`, `#91db69`, `#239063`).
- **Burn:** Ember/flame silhouette accent + `miasma_pool` burn trails along movement.
- **Chain Lightning:** Galvanic charge accent + `lightning_telegraph.gdshader` / `lightning_bolt.gdshader` arc telegraphs and strikes.
