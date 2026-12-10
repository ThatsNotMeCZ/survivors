---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Godot client

**Sole active client** ([clients.md](clients.md), [0015-godot-only-close-web](../decisions/0015-godot-only-close-web.md)). Do not edit `web/` or copy from `web/`.

Godot **4.7** + **typed GDScript**. Agent-first: sim, loaders, scenes (`.tscn`), and resources (`.tres`) are edited directly as text or generated via a one-shot `EditorScript` / `godot --headless --script`. Reserve MCP (`godot-mcp-pro`) for live editor/game state, console/debugger errors, and viewport screenshots ([mcp.md](mcp.md)).

Do not add a Godot HTML5 export preset; desktop/Steam builds are the ship target.

Every `.gd` file uses static types (`var x: int`, `-> void`, `Array[InputFrame]`). Untyped GDScript is a bug. Godot 3 APIs (`instance()`, `yield`) are a bug.

## Layout

```text
Godot/
  AGENTS.md
  hermetic-rifts/              # Godot project root
    project.godot
    export_presets.cfg         # macOS, Windows Desktop (add Linux/Steam Deck later)
    addons/godot_mcp/          # symlink -> tools/godot-mcp-pro/addons/godot_mcp
    scenes/
      boot.tscn                # main scene (WorldHost/WorldViewport + Overlay CanvasLayer)
      arena.tscn
      ui/
        main_menu.tscn         # title screen
        hall.tscn              # The Hall / vessel + A/B skill + Crucible lobby
        desk.tscn              # Alchemist's Desk (Display / Audio / Visual / Controls)
        archives.tscn          # The Archives (5-tab codex + Ledger)
        hud.tscn               # Play HUD (objective, flask + heat, 4 skills, items)
        pause.tscn             # Pause overlay
        levelup.tscn           # Hermetic Tablet draft (1.0s hold + reroll/lock/banish)
        recap.tscn             # Run end / game over + Copy Summary
    assets/
      audio/                   # music/{menu,maps,boss,overlay} + sfx/{ui,combat,world}
      shaders/                 # fx_pixel.gdshaderinc + arena/UI shaders
      sprites/                 # entities/, items/, skills/, ui/, env/, fx/, generated/
      ui/                      # baked AtlasTexture / StyleBox / Theme from ui/atlas.json
    locale/en.csv              # tr("KEY") localization table (header: keys,en)
    data/catalog/              # canonical JSON catalogs (world, loop, obstacles, crucible, ...)
    src/
      app.gd                   # autoload (App)
      audio/game_audio.gd      # Music / SFX / UI buses + VOICE_CAP pool
      sim/                     # CPU tick; no Node, no Input.*
      view/                    # arena_view.gd, biome.gd, floor_stamp.gd
      ui/                      # Control scripts + crucible_modal.gd + tr()
      data/                    # catalog.gd, archive_records.gd, game_settings.gd, display_settings.gd
      input/                   # device_map.gd -> InputFrame
      net/host_stub.gd         # host-authority stub until post-v1 co-op
      workshop/mod_source.gd   # IModSource (data packs only)
      loc/loc.gd               # TranslationServer CSV loader
      smoke/loop_smoke.gd      # headless full-run smoke test
      tools/bake_ui_atlas.gd   # ui/atlas.json -> res://assets/ui/*.tres
    tests/qa_suite.gd          # 15 headless QA suites
```

## View and UI architecture

Play loop view is `src/view/arena_view.gd`: circular arena (`arenaRadius: 2500`, `arenaRimThickness: 24`, `viewZoom: 2.2`) rendered over chunked `1024×1024` env-atlas floor stamps (`FloorStamp.build_chunks`), `{theme}-pillar` / volatile AtlasTextures, authored `{theme}-circle` plus arena-wide guiding fissures (`assets/shaders/circle_cracks.gdshader`), boss emergence cracks/rise (`assets/shaders/boss_emerge.gdshader` during `BossState.EMERGE_DURATION = 0.85s`), `vent_erupt.gdshader` for Alchemical Vent fissures/eruptions with zero camera shake, `cleave_slash.gdshader` for cleaver telegraph fissures and impact craters, skill shaders (`tether`, `brimstone_line`, `skill_impact`, `skill_cd_sweep`), elite affix shaders (`elite_outline`, `elite_affix`, `lightning_telegraph`, `lightning_bolt`), biome ambient (`ambient_biome.gdshader`), and env/boss hazard shaders (`env_hazard.gdshader`, `hazard_pool.gdshader`, `boss_geyser.gdshader`, `miasma_pool.gdshader`, `boss_shockwave.gdshader`, `boss_laser.gdshader`).

No world-space crosshair, circle waypoint arrow before discovery, or vessel heat aura is drawn in arena view; aim uses the authored OS cursor (`cursor_aim` / `cursor_aim_active`). Pillars keep sim circle collision at `obs.y` (feet) with `WorldRoot.y_sort_enabled`. The follow camera clamps to arena bounds inset by half the zoomed viewport.

Static menu chrome lives on the packed scenes so the **2D editor shows it without Play**. Re-bake `assets/ui/*.tres` after `assets/sprites/ui/atlas.json` changes:

```bash
godot --headless --path Godot/hermetic-rifts -s res://src/tools/bake_ui_atlas.gd
```

Do not instance `main_menu.tscn` / `hall.tscn` / `desk.tscn` / `archives.tscn` under `boot.tscn` via MCP `add_scene_instance`; `overlay_ui.gd` instantiates the packed scenes at runtime. `boot.tscn` hosts the world in `WorldHost`/`WorldViewport` (1920×1080 nearest-fill) with Overlay as a `CanvasLayer` sibling.

`App._ready` applies `DisplaySettings` after loading `user://settings.v1.json` (skipping window move/resize when playing embedded inside the editor). Display changes that can black-screen (mode, monitor, resolution) show a 15s Keep / Revert modal; VSync and FPS cap save immediately.

`sim` takes `frames: Array[InputFrame]` and `dt: float`. It never reads `Input`, `randi()`, or node paths. Future netcode and Workshop contracts live in [design/future.md](../design/future.md).

## Allowed files

| Write | Do not write |
|---|---|
| `.gd` (typed), `.tscn`, `.tres`, `project.godot` via file tools or one-shot `EditorScript` | invented `uid://` hashes (copy from siblings or let headless Godot resolve) |
| `locale/*.csv`, `data/catalog/*.json`, `export_presets.cfg` (no secrets) | `.godot/` cache, hardcoded player-facing strings, `.cs`, `.csproj`, `.sln`, `.godot/export_credentials.cfg`, anything under `web/` |

Scenes and resources: edit `.tscn`/`.tres` directly for clean changes, or run one `EditorScript` / `godot --headless --path Godot/hermetic-rifts -s res://src/tools/_batch_<name>.gd` for bulk node/resource generation (remove temporary scripts after). Never loop `add_node` / `update_property` over MCP. Always use file tools for `.gd` bodies rather than MCP `create_script` / `edit_script`.

## Godot MCP bridge

Bridge script: [`tools/godot-mcp-bridge/start.sh`](../../tools/godot-mcp-bridge/start.sh) (`ws://127.0.0.1:6505`). Vendor plugin: [`tools/godot-mcp-pro`](../../tools/godot-mcp-pro). Config: `.cursor/mcp.json`. Rules: `.cursor/rules/godot-mcp.mdc`, `.cursor/rules/mcp-batch-first.mdc`.

Namespace: `godot-mcp-pro` (requires Godot open with **Godot MCP Pro** enabled). Use MCP only for live state that files cannot show:

| Job | Use | Not this |
|---|---|---|
| Scenes / resources / scripts | File tools (`.tscn`/`.tres`/`.gd`) or one-shot `EditorScript` / `--headless --script` | Sequential `add_node` / `update_property` / `create_script` / `edit_script` |
| Playtest / live state | `play_scene`, `stop_scene`, `get_game_screenshot`, `get_editor_screenshot`, `capture_frames`, `simulate_action`, `get_game_scene_tree`, `get_game_node_properties` | Guessing runtime visuals or state from logs alone |
| Console / debugger / errors | `get_editor_errors`, `get_output_log`, `validate_script` (game scripts) | `validate_script` on `res://addons/godot_mcp/**` while the plugin runs |
| One-off editor config | `add_autoload`, `set_input_action`, `set_project_setting` (or `project.godot` directly) | Multi-call loops |

## Verification commands

```bash
godot --headless --path Godot/hermetic-rifts -s res://tests/qa_suite.gd
godot --headless --path Godot/hermetic-rifts -s res://src/smoke/loop_smoke.gd
godot --headless --path Godot/hermetic-rifts --quit-after 60
```
