---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Stack

| Component | Technology | Role |
|---|---|---|
| Engine & language | **Godot 4.7** + **typed GDScript** (`Godot/hermetic-rifts/`) | Sole active client ([clients.md](clients.md)) |
| Renderer | Godot **Compatibility** renderer, 1920×1080 `SubViewport` (`WorldHost`) + `CanvasLayer` UI | Desktop / Steam / Steam Deck target |
| Pixel art pipeline | Pixelorama + `pixelorama-mcp` (`tools/pixelorama/`) | Authored `.pxo` -> `Godot/hermetic-rifts/assets/sprites/` |
| Legacy prototype | Phaser 4.2.1 + TypeScript + Vite (`web/`) | **Closed / archived** ([0015-godot-only-close-web](../decisions/0015-godot-only-close-web.md)) |

Godot engineering rules: [godot.md](godot.md).

## Rejected alternatives

| Option | Reason rejected |
|---|---|
| Continue Phaser `web/` alongside Godot | Closed ([0015-godot-only-close-web](../decisions/0015-godot-only-close-web.md)); maintaining dual clients and syncing JSON/assets from `web/` caused drift. |
| Godot C# / .NET | Typed GDScript is locked ([0009-typed-gdscript](../decisions/0009-typed-gdscript.md)); faster editor loop and matches Godot skills. |
| Godot HTML5 export | Not a current ship path; desktop/Steam builds first ([godot.md](godot.md)). |
| Godot physics bodies (`RigidBody2D` / `CharacterBody2D`) on enemy swarms | CPU circle/AABB + 128px spatial hash in `src/sim/` handles swarm separation and projectile checks predictably without scene-tree overhead. |
