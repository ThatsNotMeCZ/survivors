---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Smoke test and QA verification

Headless verification runs directly against `Godot/hermetic-rifts/` via the Godot 4.7 CLI (`--headless`).

*(Historical note: the legacy Phaser `/?smoke=1` WebGL dot test in `web/` is archived along with `web/`.)*

## Commands

### 1. 15-Suite QA Suite (primary verification)

```bash
godot --headless --path Godot/hermetic-rifts -s res://tests/qa_suite.gd
```

Covers 15 automated suites in `Godot/hermetic-rifts/tests/qa_suite.gd`:
1. Headless sim purity & static typing
2. Dual RNG determinism (layout seed vs combat RNG)
3. Circular arena clamping
4. Interactive props & elemental surface alchemy (`vitriolFlash`, `shatterFrost`)
5. Open teleporter, living ritual tiers, Overheat, and drops
6. Enemies, elites (all 4 affixes), and Boss AI
7. 4 Vessels, A/B loadout, Draft tools (Reroll/Lock/Banish), and branching/special portals
8. Persistence (`ArchiveRecords` & `GameSettings`)
9. Shaders & generated assets integrity
10. Anti-idle compliance
11. SFX range fade & culling
12. Conduit removal & pixel art asset checks
13. Chain Lightning telegraph & dodging
14. Sealed Monolith event & Rift-Bound Warden
15. Extended items, procs (`on-hit`, `on-utility`, `on-critical-vent`), and anti-idle checks

### 2. Full Loop Smoke

```bash
godot --headless --path Godot/hermetic-rifts -s res://src/smoke/loop_smoke.gd
```

Simulates an automated run through stage transitions, obstacle wipes (`stage-wipe` reset checks), Transmutation Circle charging, boss duels (verifying Director halts credit spawns during boss fights), and victory.

### 3. Project Boot Check

```bash
godot --headless --path Godot/hermetic-rifts --quit-after 60
```

Verifies `project.godot`, autoloads, scenes, and scripts parse and boot without editor errors.
