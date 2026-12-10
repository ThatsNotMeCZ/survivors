---
type: decision
id: "0009"
date: 2026-11-12
status: accepted
updated: 2026-12-10
tags: [godot, language]
supersedes:
superseded_by:
---

# Typed GDScript

## Context

The native client is agent-authored. C# was considered and dropped before any `.cs` file shipped. Scenes and resources need a path agents can edit without a live editor.

## Decision

Godot 4.7 with typed GDScript. Every `.gd` file uses static types. Edit `.tscn` / `.tres` as text or generate them with a one-shot `EditorScript` / `godot --headless --script`. Reserve `godot-mcp-pro` for live editor and game state, console errors, and screenshots.

Owner: [godot.md](../tech/godot.md), [mcp.md](../tech/mcp.md).

## Consequences

Untyped GDScript and Godot 3 APIs are bugs. C# is out of the tree. MCP is not the authoring loop for scene files.

## Alternatives considered

- **C#.** Dropped before any `.cs` shipped.
- **Untyped GDScript.** Weaker for agents and for `Array[InputFrame]` contracts.
- **MCP-only scene edits (`add_node` loops).** Rejected for more than a few ops. See [mcp.md](../tech/mcp.md).
