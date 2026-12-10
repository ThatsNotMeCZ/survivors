---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Pixelorama MCP

Agent-driven pixel art through [Pixelorama-MCP](https://github.com/abidoo22/pixelorama-mcp) (submodule `tools/pixelorama-mcp`). Stdio bridge: [`tools/pixelorama-mcp-bridge/start.sh`](../../tools/pixelorama-mcp-bridge/start.sh). HTTP bridge in Pixelorama: `http://127.0.0.1:7373`.

Does not share a port with Godot MCP (`ws://127.0.0.1:6505`, namespace `godot-mcp-pro`). Art jobs use namespace `pixelorama-mcp`. Scenes and GDScript stay on Godot.

Authored `.pxo` projects live in [`tools/pixelorama/`](../../tools/pixelorama/). Finished PNGs and compact entity sidecars publish directly into `Godot/hermetic-rifts/assets/sprites/`. Layout and sidecars: [sprites.md](sprites.md). Style: [design/style.md](../design/style.md).

Upstream drawing recipes: [AGENTIC_DRAWING_PLAYBOOK.md](https://github.com/abidoo22/pixelorama-mcp/blob/main/AGENTIC_DRAWING_PLAYBOOK.md).

## Prerequisites

- Pixelorama **v1.1.10-v1.2.4+**
- Node.js **>= 18**
- Submodule: `git submodule update --init tools/pixelorama-mcp`

## Human editor checklist

Agents print this list and wait when the bridge is down. They do not click Pixelorama for the human. Once `/health` responds, continue via MCP.

1. Install Pixelorama (standard build).
2. First clone: `git submodule update --init tools/pixelorama-mcp`. MCP runs `bash` + `tools/pixelorama-mcp-bridge/start.sh` in `args`.
3. Open Pixelorama -> **Edit -> Preferences** (`Ctrl+,`) -> **Extensions** -> **Add Extension** -> `tools/pixelorama-mcp/pixelorama-plugin/PixMcpBridge.pck`. Enable **pix-MCP Bridge**. Restart Pixelorama.
4. Confirm `curl http://127.0.0.1:7373/health` returns `"status":"ok"`.
5. Reload MCP so `create_canvas`, `draw_pixels_fast`, and `capture_canvas_image` appear.

Do not commit `PixMcpBridge.pck` into survivors; it ships in the submodule.

## Disconnected checklist

If MCP tools time out or `:7373` is unreachable:

1. Pixelorama is open.
2. **pix-MCP Bridge** is enabled under Extensions (re-add `.pck` after submodule updates).
3. Pixelorama was restarted after enabling.
4. **Flatpak Pixelorama** (`com.orama_interactive.Pixelorama`): grant loopback + workspace access:
   `flatpak override --user --share=network --filesystem="/mnt/Disk P/Work/survivors" com.orama_interactive.Pixelorama`
5. `curl http://127.0.0.1:7373/health` succeeds.
6. Port **7373** is Pixelorama. Port **6505** is Godot. Do not swap them.

Print this list and stop. Do not invent binary PNGs with `write_file`.

## Hermetic Rifts playbook

Agent workflow: [`.agents/skills/pixelorama-survivors/SKILL.md`](../../.agents/skills/pixelorama-survivors/SKILL.md). Rule: [`.cursor/rules/pixelorama-survivors-art.mdc`](../../.cursor/rules/pixelorama-survivors-art.mdc).

- Palette: [`tools/pixelorama/resurrect-64.pal`](../../tools/pixelorama/resurrect-64.pal) plus **`#000000`**. No other hex (no `#120a0d`).
- Outline `#000000`. Silhouette over micro-detail. Arena camera is 3/4 top-down; creatures face **right** (`flipX` for left in game).
- **Study siblings first:** inspect 1-2 completed siblings (`capture_canvas_image` + tight `get_region`) to match border depth, top-left bevel lighting, corner ornaments, material ramps, and detail density.
- Keep authored **noise**: bodies use clustered 2-4 adjacent palette shades, not large single-color fills. On existing sheets, patch a tight bbox with `draw_pixels_fast`; never run `fill_area`, `remap_to_palette`, global `color_replace`, or `clean_isolated_pixels`.
- Entity frame sizes: mite **24**, spitter **28**, vessel **32×48**, elite **40**, boss **64**. Icons **24**. FX stills typically **32** facing `+X`.
- Horizontal strip of equal frames. Pixelorama animation tags are **1-based** (`idle`, `walk`, `dead`, `attack`, or `attack-*`).
- **Batch/script-first ([mcp.md](mcp.md)):** Never draw or assemble animations via sequential MCP calls. Use local Python + Pillow -> `import_image` / `import_spritesheet`, one `eval_gdscript` returning `Image`/`PackedByteArray`, or one `draw_pixels_fast` call. Reserve MCP for final `capture_canvas_image` QA, `save_project`, and `export_image`. `eval_gdscript` stays inside `tools/pixelorama/` - never for Godot game scripts.
- Open `tools/pixelorama/{id}.pxo` when it exists instead of creating a blank canvas.

**Do not** keep `_ref` / `_in` / `_raw` or Comfy folders in-repo. Do not overwrite Godot assets from `web/` (`tools/sync-godot-content` is disabled per ADR `0015`). Do not auto-rebuild `env/atlas.png`; env atlas frames stay in `world.pxo` and [`tools/environment.md`](../../tools/environment.md).

## Export flow

1. MCP `export_image` -> `tools/pixelorama/export/{id}.png` (keep `.pxo` under `tools/pixelorama/{id}.pxo`).
2. Optional Pixelorama JSON export beside the PNG.
3. Publish directly to `Godot/hermetic-rifts/assets/sprites/`:

```bash
./tools/pixelorama/publish-sprite.sh entity frost-mite
# kind: entity | item | skill | fx | env-frame
```

For `entity` with a `.json` export, `publish-sprite.sh` converts Pixelorama tags via `tools/pixelorama/pxo-tags-to-compact.mjs` and writes the compact sidecar directly into `Godot/hermetic-rifts/assets/sprites/entities/{id}.json`. `env-frame` copies a standalone PNG into `Godot/hermetic-rifts/assets/sprites/env/{id}.png` without modifying `env/atlas.json`.

For UI atlas updates from `gui_agent.pxo`:

```bash
python3 tools/pixelorama/pack_ui_atlas_from_gui.py
godot --headless --path Godot/hermetic-rifts -s res://src/tools/bake_ui_atlas.gd
```

## Smoke

```bash
git submodule update --init tools/pixelorama-mcp
curl -sf http://127.0.0.1:7373/health
node tools/pixelorama/pxo-tags-to-compact.mjs tools/pixelorama/export/frost-mite.json
```
