---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# MCP Batch-First Policy

Local MCP bridges (`godot-mcp-pro` on `:6505`, `pixelorama-mcp` on `:7373`) exist to observe live state and run one-shot actions — not to execute repetitive mutations one call at a time.

## Core rule

- **Never** loop granular MCP calls (`add_node`, `update_property`, per-pixel/per-layer/per-frame edits).
- **Threshold:** If a task needs **more than 2–3 sequential operations**, write and run **one** script or **one** batch payload that performs everything at once and returns only the final result or error.

## Godot (`godot-mcp-pro`)

- **Authoring:** Edit `.tscn`, `.tres`, and `.gd` directly with file tools (copy valid `uid://` / `ExtResource` from siblings; never invent UIDs), or run a one-shot `EditorScript` / `godot --headless --path Godot/hermetic-rifts -s res://src/tools/_batch_<name>.gd` (remove temporary scripts after).
- **MCP only for live state:** live scene/game tree inspection, `get_editor_errors` / `get_output_log`, `play_scene` / `stop_scene`, `simulate_action`, and `get_game_screenshot` / `get_editor_screenshot` / `capture_frames`.
- Details: [godot.md](godot.md) and `.cursor/rules/godot-mcp.mdc`.

## Pixelorama (`pixelorama-mcp`)

- **Bulk generation / sheets / palettes:** Write a local Python + Pillow script to generate or edit the PNG, then import once with `import_image` / `import_spritesheet`, or run a single `eval_gdscript` returning `Image` / `PackedByteArray`.
- **Tight noisy patches:** Compute the patch in memory and flush via one `draw_pixels_fast` call (`[x, y, '#hex', ...]`).
- **MCP only for:** `open_project`, palette switch, final `capture_canvas_image` QA, `save_project`, and `export_image` (then `./tools/pixelorama/publish-sprite.sh`).
- Details: [pixelorama-mcp.md](pixelorama-mcp.md) and `.cursor/rules/pixelorama-mcp.mdc`.
