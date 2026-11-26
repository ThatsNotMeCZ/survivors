# AGENTS — Godot client

**Default implementation target.** Native sibling of the Phaser itch client. Godot **4.7** + typed GDScript. Canon project root is `Godot/hermetic-rifts/` (`Godot/hermetic-rifts/project.godot`). Checklist: `knowledge/tech/godot.md`. Unspecified change prompts land here; do not also edit `web/` unless named.

## Read first

1. `../knowledge/README.md` — index
2. `../knowledge/tech/godot.md` — GDScript, MCP scenes, editor checklist
3. `../knowledge/tech/clients.md` — default Godot; web only when named
4. `../knowledge/design/future.md` — loc keys, `InputFrame`, Workshop, controller, mobile
5. `../.cursor/rules/godot.mdc` — hard constraints
6. `../tools/godot-mcp-bridge/` — Cursor MCP stdio → plugin WS 6505

## Layout

Paths are relative to `Godot/hermetic-rifts/`.

| Path | Role |
|---|---|
| `scenes/*.tscn` | Packed scenes. Edit via file tools or one-shot `EditorScript`; copy valid `uid://` / `ExtResource`. |
| `scenes/boot.tscn` | Main scene. |
| `src/app.gd` | Autoload. |
| `src/sim/` | CPU tick. No `Node`, no `Input.*`. `tick(state, frames, dt)`. |
| `src/view/` | Draws sim state. |
| `src/ui/` | Control scripts + `tr("KEY")`. |
| `src/data/` | Loads `res://data/catalog/*.json` (same schema as `web/src/data/*.json`). |
| `src/input/` | Devices → `InputFrame`. |
| `src/net/` | Host-authority stubs until co-op ships. |
| `src/workshop/` | `IModSource`. Data packs only. |
| `locale/*.csv` | All player-facing copy. |

## Do not

- Loop granular MCP calls (`add_node`, `update_property`, `create_script`, `edit_script`). For > 2–3 scene/resource ops, edit `.tscn`/`.tres`/`.gd` directly or run one `EditorScript` / `godot --headless --script`. Reserve `godot-mcp-pro` for live editor/game state, errors, and viewport screenshots.
- Hardcode player-facing English. Use `tr("KEY")`.
- Ship untyped GDScript or Godot 3 APIs (`instance()`, `yield`).
- Fork a second catalog schema. Godot numbers live in `data/catalog/*.json` (same shape as `web/src/data/*.json`). A default task does not also patch Phaser.
- Read `Input` scancodes or `randi()` inside `src/sim/`.
- Add a Godot HTML5 export. itch stays Phaser.
- Load `.gd` / `.dll` / `.cs` from Workshop packs.

## Commands (once the project exists)

```bash
godot --headless --path Godot/hermetic-rifts -s res://src/smoke/loop_smoke.gd
godot --headless --path Godot/hermetic-rifts --quit-after 60
```
