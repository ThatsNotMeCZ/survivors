---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Godot client

**Default implementation target** ([clients.md](clients.md)). Unspecified change prompts land here. Do not also edit `web/` unless the prompt names web / Phaser / itch / both.

Godot **4.7** + **typed GDScript**. Agent-first: sim, loaders, scenes (`.tscn`), and resources (`.tres`) are edited directly as text or generated via a one-shot `EditorScript` / `godot --headless --script`. Reserve MCP (`godot-mcp-pro`) for live editor/game state, console/debugger errors, and viewport screenshots ([mcp.md](mcp.md)).

itch HTML5 stays Phaser ([clients.md](clients.md)). Godot can export to web; that is not a ship path. Do not add a Godot HTML5 export preset.

Every `.gd` file uses static types (`var x: int`, `-> void`, `Array[InputFrame]`). Untyped GDScript is a bug. Godot 3 APIs (`instance()`, `yield`) are a bug.

## Layout

```
Godot/
  AGENTS.md
  hermetic-rifts/            # Godot project root (keep nested)
    project.godot
    addons/godot_mcp/        # symlink → tools/godot-mcp-pro/addons/godot_mcp
    scenes/
      boot.tscn              # main scene
      arena.tscn
      ui/main_menu.tscn      # title screen (web #main-menu); inspect this in 2D
      ui/hall.tscn           # The Hall / lobby (web #hall); inspect this in 2D
      ui/desk.tscn           # Alchemist's Desk / settings (web #settings-dialog)
      ui/archives.tscn       # The Archives (web #archives); inspect this in 2D
      ui/hud.tscn            # Play HUD (web #hud-play): objective, flask, skills, items
      ui/pause.tscn          # Pause overlay (web #pause-view)
      ui/levelup.tscn        # Tablet select (web #levelup-view)
      ui/recap.tscn          # Run end / game over (web #runend-view)
    assets/ui/               # baked AtlasTexture / StyleBox / Theme from atlas JSON
    locale/en.csv
    data/catalog/            # byte-identical copy of web/src/data/*.json
    src/
      app.gd                 # autoload
      sim/                   # CPU tick; no Node, no Input.*
      view/                  # draws sim state (may attach to scene nodes)
      ui/                    # Control scripts + tr()
      data/                  # JSON catalog loader
      input/                 # device → InputFrame
      net/                   # host-authority stubs only until co-op ships
      workshop/              # IModSource; local folder first
      loc/                   # TranslationServer helpers
      tools/bake_ui_atlas.gd # JSON atlas → res://assets/ui/*.tres
```

Play loop view is `src/view/arena_view.gd`: chunked `1024x1024` env-atlas floor stamp (`FloorStamp.build_chunks` across the 6000x6000 arena), `{theme}-pillar` / volatile AtlasTextures, authored `{theme}-circle` plus arena-wide floor cracks (`assets/shaders/circle_cracks.gdshader`), boss emergence cracks/rise (`assets/shaders/boss_emerge.gdshader` during `BossState.emerge_remain`), `vent_erupt.gdshader` for Alchemical Vent fissures/eruptions with zero camera shake, `cleave_slash.gdshader` for cleaver telegraph fissures/veins and sweeping blade arcs (`ai.fx` ember/rime), skill shaders (`tether`, `brimstone_line`, `skill_impact`, `skill_cd_sweep`), elite affix, biome ambient (`ambient_biome.gdshader` camera-space particles), env/boss hazard shaders. No circle waypoint arrow, world-space crosshair, or vessel heat aura is drawn in arena view; aim is the authored OS cursor (`cursor_aim` / `cursor_aim_active`). HUD objective copy and the HUD overheat arc stay active. Pickups preserve their authored sprites through drop, magnet fly-in, and collect without falling back to old procedural gem sprites. Environment hazards bind `UiAtlas.env_image("{theme}-hazard-*")` (blit, UV 0-1) scaled to `radius * 2`, then `env_hazard.gdshader` feathers the rim (radial + Bayer) into the floor stamp and overlays flow / micro-bubbles on the liquid interior only. Missing frames fall back to a procedural mask. Boss telegraphs stay on `hazard_pool.gdshader` (pulse reads pillar uniforms for Absolute Zero shelter wedges). Aether Laser is `boss_laser.gdshader` on a beam sprite from boss to `laser_end`. Pillars keep sim circle collision at `obs.y` (feet); sprite origin matches web `(frameH - radius) / frameH` and `WorldRoot.y_sort_enabled` occludes the player when standing north of the shaft. Fodder MultiMesh uses Y-flipped QuadMesh and origin-preserving flip. Player sprite faces movement, not aim. The follow camera clamps its center to the arena rect (`world.json` width/height) inset by half the zoomed viewport, and stays centered on an axis when the arena is smaller than the view. Floor tiles use the same per-biome darken as web (`FloorStamp`); walls/borders stay undarkened. HUD IA matches web `#hud-play` (objective fill inside `hud-objective`, flask HP circular well 64px at `(6, 35)` in the 90x104 `hud-flask` sprite matching web `.flask-body`, fill drawn on top of the flask art so the liquid level is visible, 4 skill slots space-between in `hud-skill-dock` with 24px icons centered in the 40px wells). The Hall displays 24px authored stat icons (`icon-*`), a 4x2 stacked A/B skill selector per slot (selected highlighted, unselected muted, locked B dimmed with `icon-lock` and unlock tooltip, no toggle pill), and a 276x92 Commence `btn-cta`. Alchemist's Desk (`700px` wide) uses 4 tabbed categories (`Display`, `Audio`, `Visual`, `Controls`) styled with `desk-tab` and `desk-check-off`/`desk-check-on`. Pause and Archives use 24px authored `TextureRect` icons (`UiAtlas.make_icon`) with zero unsupported Unicode label glyphs. Pause keeps inventory panel **340px**, `pause-inventory` inset **28px** so 48px chips sit snugly in the well with 4px separation, item tooltip parchment pad **46/38/46/44** at 300px, plaque buttons **58px** tall, empty-inventory copy centered in the box. Tablet select is `scenes/ui/levelup.tscn` (`sting-banner` 9-slice caps, card name/desc insets match web, no 1/2/3 tip; `offer_1`-`offer_3` still pick). Run end is `scenes/ui/recap.tscn` (web `#runend-view`: sting-banner kicker/title/sub, parchment stats, discoveries, vessel relics, Run Again and demo Wishlist `btn-cta` at **84px** height over the taller `btn-cta` 9-slice, Return to Hall **58px** plaque, no key hints). Player afterimages spawn on dash **and** fast move (`pspeed > 18`, same as web `stepGhosts`). The Hall seal is centered on the vessel's feet (`u_center` at sprite bottom-center). Daily Rite toggle is 52px and shares its rect with the StyleBox; the seed line sits below, not inside the button. The Daily Rite checkbox is an 18x18 square (`SIZE_SHRINK_CENTER`, matching min/max size) so the HBox cannot stretch it.

Static menu chrome (textures, 9-slice buttons, shaders) lives on the packed scene so the **2D editor shows it without Play**. Runtime scripts keep `tr("KEY")`, vessel idle animation, and signals. Re-bake after `atlas.json` changes:

```bash
godot --headless --path Godot/hermetic-rifts -s res://src/tools/bake_ui_atlas.gd
```

Do not instance `main_menu.tscn` / `hall.tscn` / `desk.tscn` / `archives.tscn` under `boot.tscn` via MCP `add_scene_instance` — that marks children editable and overrides packed textures. `overlay_ui.gd` instantiates the packed scenes at runtime. Open `res://scenes/ui/main_menu.tscn`, `hall.tscn`, `desk.tscn`, or `archives.tscn` in 2D to inspect UI; `boot.tscn` hosts the world in `WorldHost`/`WorldViewport` (1920×1080 nearest-fill) with Overlay as a CanvasLayer sibling. The Hall backdrop is `assets/shaders/hall_backdrop.gdshader` (port of `web/src/ui/hall-backdrop.ts`). Alchemist's Desk is a parchment modal over the current screen (`scenes/ui/desk.tscn`: `Scroll` + `ConfirmBar`). `App._ready` calls `DisplaySettings.apply` after `GameSettings.load_or_default()` so window mode / monitor / resolution / vsync / fps cap persist. Editor Game-tab play skips window mode/size/screen (embedded window cannot move); VSync and FPS still apply. Exported builds apply the full display set. Display changes that can black-screen (mode, monitor, resolution) snapshot then show Keep / Revert for 15s; VSync and FPS save immediately. Web keeps a browser fullscreen toggle.

`sim` takes `frames: Array[InputFrame]` and `dt: float`. It does not read `Input`, `randi()`, or node paths. View and UI sit outside the tick. Future netcode and Workshop contracts are in [design/future.md](../design/future.md).

## Allowed files

| Write | Do not write |
|---|---|
| `.gd` (typed), `.tscn`, `.tres`, `project.godot` via file tools or one-shot `EditorScript` | invented `uid://` hashes (copy from siblings or let headless Godot resolve) |
| `locale/*.csv`, catalog JSON copies, `export_presets.cfg` (no secrets) | `.godot/` cache, hardcoded player-facing strings, `.cs`, `.csproj`, `.sln`, `.godot/export_credentials.cfg` |

Scenes and resources: edit `.tscn`/`.tres` directly for clean changes, or run one `EditorScript` / `godot --headless --path Godot/hermetic-rifts -s res://src/tools/_batch_<name>.gd` for bulk node/resource generation (remove temporary scripts after). Never loop `add_node` / `update_property` over MCP.

`.gd` scripts live under `src/` or next to a scene under `scenes/`. Always use Cursor file tools for `.gd` bodies — do not use MCP `create_script` / `edit_script`.

Register autoload `App` (`src/app.gd`) in `project.godot` or one `add_autoload` call. Persistence is `user://records.v1.json` and `user://settings.v1.json` (`windowMode`, `screenIndex`, `resolutionW`/`H`, `vsync`, `maxFps` plus audio / shake / VFX). Native display lives in `src/data/display_settings.gd`, not a browser API.

Default renderer: **Compatibility** (2D, Steam Deck, later mobile). Viewport 1920×1080. Texture filter **Nearest**. Stretch: `canvas_items` / `expand` / `fractional` (UI oversamples glyphs at window size). World lives in `WorldHost` (`SubViewportContainer`, nearest fill, mouse STOP so aim maps into the SubViewport) → `WorldViewport` 1920×1080 with pixel snap; Overlay is a CanvasLayer sibling so text is not baked into the world framebuffer. Overlay root `MOUSE_FILTER_IGNORE` lets empty chrome pass clicks through.

## Godot MCP bridge

Cursor talks to [tools/godot-mcp-bridge](../../tools/godot-mcp-bridge) (stdio). That process listens on `ws://127.0.0.1:6505`. The vendor plugin ([tools/godot-mcp-pro](../../tools/godot-mcp-pro)) is a **WebSocket client** and connects by itself. Config: `.cursor/mcp.json`. Rules: `.cursor/rules/godot-mcp.mdc`, `.cursor/rules/mcp-batch-first.mdc`. Pixelorama art MCP is a separate stdio server on `http://127.0.0.1:7373` ([pixelorama-mcp.md](pixelorama-mcp.md)).

Namespace: `godot-mcp-pro` (requires Godot open with **Godot MCP Pro** enabled). **Do not** use MCP for repetitive scene/code edits (> 2–3 ops → file edit or headless `EditorScript`). Use MCP only for live state that files cannot show:

| Job | Use | Not this |
|---|---|---|
| Scenes / resources / scripts | File tools (`.tscn`/`.tres`/`.gd`) or one-shot `EditorScript` / `--headless --script` | Sequential `add_node` / `update_property` / `create_script` / `edit_script` |
| Playtest / live state | `play_scene`, `stop_scene`, `get_game_screenshot`, `get_editor_screenshot`, `capture_frames`, `simulate_action`, `get_game_scene_tree`, `get_game_node_properties` | Guessing runtime visuals or state from logs alone |
| Console / debugger / errors | `get_editor_errors`, `get_output_log`, `validate_script` (game scripts) | `validate_script` on `res://addons/godot_mcp/**` while the plugin runs |
| One-off editor config | `add_autoload`, `set_input_action`, `set_project_setting` (or `project.godot` directly) | Multi-call loops |

## Human editor checklist

Agents print this list and wait. They do not click the editor for the human. Once MCP is connected, use MCP for steps 4–5.

1. Install **Godot 4.7** (standard build, not .NET).
2. Project Manager → Open `Godot/hermetic-rifts/` (nested project root). Renderer: Compatibility. Version-control metadata: Git **files only** (no nested `.git`).
3. First clone: Cursor MCP runs `bash` + `tools/godot-mcp-bridge/start.sh` in `args` (never put the workspace path in `command`; `Disk P` would spawn `/mnt/Disk`). The wrapper `bun install`s the SDK if `node_modules` is missing. Reload MCP after that.
4. Enable plugin **Godot MCP Pro**. Keep the editor open.
5. MCP: `create_scene` `res://scenes/boot.tscn`, set Main Scene, `add_autoload` `App`.
6. Later, not now: export templates, signing, Android SDK, Steam app ID.

After the human finishes a step that MCP cannot do, continue via MCP + GDScript.

## Git ignore

Keep these out of version control (root `.gitignore`):

```
Godot/**/.godot/
Godot/**/export_credentials.cfg
tools/godot-mcp-bridge/node_modules/
```

Commit `project.godot`, `locale/`, `.gd` scripts, MCP-saved `.tscn`, and `export_presets.cfg` without credentials.

## Smoke (once the project exists)

```bash
godot --headless --path Godot/hermetic-rifts -s res://src/smoke/loop_smoke.gd
godot --headless --path Godot/hermetic-rifts --quit-after 60
```

Loop-smoke is the native equivalent of `bun run smoke:loop` (victory, obstacles 14/8/9, no director during boss). Quit-after only checks the editor project loads.
