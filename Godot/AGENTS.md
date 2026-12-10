# AGENTS - Godot client

**Sole active implementation target.** Godot **4.7** + typed GDScript. Canon project root is `Godot/hermetic-rifts/` (`Godot/hermetic-rifts/project.godot`). Checklist: `knowledge/tech/godot.md`. The legacy Phaser client in `web/` is permanently closed and archived (ADR `0015`); never edit `web/` or sync from `web/`.

## Read first

1. `../knowledge/README.md` - index
2. `../knowledge/tech/godot.md` - GDScript, MCP scenes, editor checklist
3. `../knowledge/tech/clients.md` - Godot-only ownership
4. `../knowledge/design/future.md` - loc keys, `InputFrame`, Workshop, controller, mobile
5. `../.cursor/rules/godot.mdc` - hard constraints
6. `../tools/godot-mcp-bridge/` - Cursor MCP stdio -> plugin WS 6505

## Layout

Paths are relative to `Godot/hermetic-rifts/`.

| Path | Role |
|---|---|
| `scenes/*.tscn` | Packed scenes. Edit via file tools or one-shot `EditorScript`; copy valid `uid://` / `ExtResource`. |
| `scenes/boot.tscn` | Main scene. |
| `src/app.gd` | Autoload (`App`). |
| `src/sim/` | CPU tick. No `Node`, no `Input.*`. `tick(state, frames, dt)`. |
| `src/view/` | Draws sim state. |
| `src/ui/` | Control scripts + `tr("KEY")`. |
| `src/data/` | Loads `res://data/catalog/*.json` + `ArchiveRecords` + `GameSettings`. |
| `src/input/` | Devices -> `InputFrame`. |
| `src/net/` | Host-authority stubs until post-v1 co-op ships. |
| `src/workshop/` | `IModSource`. Data packs only. |
| `locale/*.csv` | All player-facing copy. |
| `tests/qa_suite.gd` | 15 headless QA suites. |

## Do not

- Loop granular MCP calls (`add_node`, `update_property`, `create_script`, `edit_script`). For > 2-3 scene/resource ops, edit `.tscn`/`.tres`/`.gd` directly or run one `EditorScript` / `godot --headless --script`. Reserve `godot-mcp-pro` for live editor/game state, errors, and viewport screenshots.
- Hardcode player-facing English. Use `tr("KEY")`.
- Ship untyped GDScript or Godot 3 APIs (`instance()`, `yield`).
- Hardcode balance numbers in `src/sim/`. Keep them in `data/catalog/*.json`.
- Read `Input` scancodes or `randi()` inside `src/sim/`.
- Add a Godot HTML5 export or edit `web/`.
- Load `.gd` / `.dll` / `.cs` from Workshop packs.

## Commands

```bash
godot --headless --path Godot/hermetic-rifts -s res://tests/qa_suite.gd
godot --headless --path Godot/hermetic-rifts -s res://src/smoke/loop_smoke.gd
godot --headless --path Godot/hermetic-rifts --quit-after 60
```
