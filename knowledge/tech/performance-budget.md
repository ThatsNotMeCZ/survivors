---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Performance budget

Design the Godot sim and view around these caps (`Godot/hermetic-rifts/data/catalog/loop.json`, `world.json`, `obstacles.json`). Raising a cap requires updating the catalog JSON, this note, and running `loop_smoke.gd` plus `tests/qa_suite.gd`.

## Live pools

| Layer | Cap | Source / Implementation |
|---|---|---|
| Fodder | `42` | `loop.maxFodder` (`director.maxFodderCap: 42`), CPU pool + spatial hash (`hashCell: 128`) |
| Elites | `8` (`3` pre-activation, `1.2x` during Hold) | `loop.maxElites` / `director.preActivationEliteCap` / `teleporter.chargingEliteCapMul` |
| Specialists | `6` (`maxSnipers: 3`) | `loop.maxSpecialists` / `director.maxSnipers` |
| Boss | `1` | `BossState` + `boss_hazards` pool |
| Projectiles | `160` | `world.maxProjectiles`, CPU pool + spatial hash |
| XP / Essence gems | `999` | `loop.maxGems`, magnetized pickup |
| Lore drops | `8` | `LorePool`, max one live per entity id |
| Obstacles & arena objects | `48` props + `26` hazards + `30` volatiles + `12` vents + `2-3` obelisks + optional monolith + `8` dynamic pools | `obstacles.json` (`counts`, `alchemicalVent`, `siphonObelisk`, `sealedMonolith`, `dynamicHazards`) |
| Arena floor | Circular `arenaRadius: 2500` (`4000×4000` world metadata) | Cached `1024×1024` `FloorStamp.build_chunks` tiles (outer chunks culled) |
| SFX voices | `12` simultaneous `AudioStreamPlayer`s | `GameAudio.VOICE_CAP` + sliding 1s per-id rate limits |
| Target frame rate | `60 fps` | `1080p` Compatibility renderer |

## Bottlenecks to avoid

- O(N²) enemy/projectile checks without the 128px `SpatialHash`.
- Per-frame `Node` allocation or `add_child`/`queue_free` churn for fodder, projectiles, or gems inside `arena_view.gd` (use `MultiMeshInstance2D` / fixed pools).
- Running `Input.*`, `randi()`, or `Node` queries inside `src/sim/`.
- Uncached floor stamping over the `5000px` circular arena diameter (keep `FloorStamp.build_chunks` at `1024×1024`).
