# Pixelorama MCP cheatsheet (Survivors)

Namespace `pixelorama-mcp`. Inspect schema before calling. Palette swatches: `get_palette_colors` or [`tools/pixelorama/resurrect-64.pal`](../../../../tools/pixelorama/resurrect-64.pal) — do not paste all 64 hex here.

## Task → tool

| Task | Tool / path |
|---|---|
| Bulk new sprite / sheet / palette | Local Python + Pillow PNG → `import_image` / `import_spritesheet`, or 1× `eval_gdscript` |
| Open existing art | `open_project` (absolute `.pxo` path) |
| Study sibling style | `capture_canvas_image` + small `get_region` on a completed sibling |
| First look / dimensions | `get_canvas_info` (`describe_canvas` only if tags unknown) |
| Active palette | `switch_palette` `name` Resurrect 64 |
| Read pixels in bbox | `get_region` (tight rect only) |
| Write tight patch | One `draw_pixels_fast` stride 3 `[x, y, '#hex', ...]` |
| QA holes / orphans / bbox | `validate_sprite` |
| Color histogram | `get_palette_usage` |
| Final visual check | `capture_canvas_image` crop + `scale` 4–8 (1–2× max); reject & fix if flat or off-style |
| Stage PNG | `save_project` + `export_image` → `tools/pixelorama/export/{id}.png` |
| Ship | shell `./tools/pixelorama/publish-sprite.sh <kind> <id>` |

`draw_pixels` (object array) only when a handful of pixels need named blend. Prefer `draw_pixels_fast`. Safe batch ~300k elements (~100k pixels). Split larger passes.

## Do not

| Tool / action | Why |
|---|---|
| `fill_area`, large `draw_rect` on bodies | Flatten noise into single-color blocks |
| `remap_to_palette` on finished entities | Global quantize kills authored noise |
| `color_replace` of a fill color | Wipes shade variation |
| `clean_isolated_pixels` | Treats noise as orphans |
| `generate_sprite` without `get_region` | Invents flat fills, ignores existing art |
| `apply_gradient` on creature shapes | Smooth ramps, not palette clusters |
| Full-frame `get_region` / extra `describe_canvas` | Burns tokens |
| Layer-by-layer / frame-by-frame MCP loops | Use Pillow + `import_image`/`import_spritesheet` or one `eval_gdscript` |
| `capture_canvas_image` every stroke | Image payloads dominate context; capture once at final QA |
| File `Write` of PNG | Bypass Pixelorama; forbidden |
| Hex outside Resurrect 64 + `#000000` | Includes legacy `#120a0d` |

## Allowed flatten (narrow)

- `eval_gdscript` procedural tiles in `world.pxo` only.
- Inner stretchable 9-slice content well of a UI panel in `gui*.pxo` (frames, corners, dividers, and icons must still be multi-tone shaded).
- Tiny 1–3 px solids: pupils, 1px outline `#000000`, UI dots.
