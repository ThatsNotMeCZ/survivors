# AGENTS

2D survivor-like (Vampire Survivors pacing + Risk of Rain 2 director). **Sole active client is Godot 4.7 typed GDScript in `Godot/hermetic-rifts/`**. The legacy Phaser HTML5 prototype in `web/` is permanently closed and archived (ADR `0015`); do not edit `web/`.

## Read first

1. `knowledge/README.md` - design + tech canon
2. `knowledge/AGENTS.md` - where notes go; ADRs; learnings
3. `knowledge/tech/clients.md` - Godot-only client ownership (web closed)
4. `.cursor/rules/` - hard constraints (`godot-default.mdc`, `godot.mdc`, `mcp-batch-first.mdc`)
5. `Godot/AGENTS.md` + `knowledge/tech/godot.md` - Godot client (typed GDScript, file/script scenes, live MCP `godot-mcp-pro`)
6. `knowledge/tech/mcp.md` + `knowledge/tech/pixelorama-mcp.md` - batch-first MCP policy & Pixelorama pipeline

## Layout

| Path | Role |
|---|---|
| `Godot/hermetic-rifts/` | Sole active game client (Godot 4.7 typed GDScript) |
| `knowledge/` | Design, tech, ADRs, learnings |
| `changelog/` | Player-facing updates |
| `tools/` | Art pipeline (`tools/pixelorama/`) & MCP bridges |
| `tools/pixelorama-mcp/` | Pixelorama MCP submodule (stdio via `tools/pixelorama-mcp-bridge/`) |
| `sources/` | Raw audio packs |
| `web/` | **Closed / archived** legacy Phaser HTML5 prototype (do not edit) |

Clone with submodules (`git clone --recurse-submodules` or `git submodule update --init tools/pixelorama-mcp`). Pixelorama MCP: [knowledge/tech/pixelorama-mcp.md](knowledge/tech/pixelorama-mcp.md).

## Commands (Godot)

```bash
godot --headless --path Godot/hermetic-rifts -s res://tests/qa_suite.gd
godot --headless --path Godot/hermetic-rifts -s res://src/smoke/loop_smoke.gd
godot --headless --path Godot/hermetic-rifts --quit-after 60
```

## Commands (Pixelorama MCP)

```bash
git submodule update --init tools/pixelorama-mcp
curl -sf http://127.0.0.1:7373/health   # Pixelorama + pix-MCP Bridge
./tools/pixelorama/publish-sprite.sh entity frost-mite
```
