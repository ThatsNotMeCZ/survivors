# Knowledge base

Canonical notes for humans and agents. Update these when a design decision lands. Do not keep lore only in chat. Agents: read [AGENTS.md](AGENTS.md) for where notes go, frontmatter, and what you may write without asking.

**Sole active client: Godot 4.7 typed GDScript in `Godot/hermetic-rifts/`.** The legacy Phaser HTML5 web demo in `web/` is permanently closed and archived ([0015-godot-only-close-web](decisions/0015-godot-only-close-web.md)); do not edit `web/` or sync from `web/`. All numbers live in `Godot/hermetic-rifts/data/catalog/*.json`.

Live state: **4 main chambers + 3 special stages**, **4 vessels** (with 4×2 A/B skill variants = 32 skills), **26 items** (14 locked), **17 entities** (including 6 Seal Guardians + Rift-Bound Warden mini-boss), **4 elite affixes** (Noxious, Shielder, Burn, Chain Lightning), **Crucible meta-upgrades**, **Alchemical Vents**, **Siphon Obelisks**, **Sealed Monolith**, **Mercury Geodes**, **Overheat / Critical Vent**, and **Alchemy Reactions**.

## Design

| File | What it answers |
|---|---|
| [design/concept.md](design/concept.md) | What the game is |
| [design/anti-idle.md](design/anti-idle.md) | Why VS goes idle and how we don't |
| [design/gameloop.md](design/gameloop.md) | Run loop, 4 main + 3 special chambers, Crucible, Daily Rite |
| [design/style.md](design/style.md) | Art, shaders, UI tokens, and readability |
| [design/combat.md](design/combat.md) | Aimed primary (locked A), Overheat, reactions, enemies, bosses |
| [design/future.md](design/future.md) | Co-op, Workshop, loc, gamepad, mobile - do not block |
| [backlog.md](backlog.md) | Active Godot implementation tasks and WIP specs |

## Decisions

| File | What it answers |
|---|---|
| [decisions/_index.md](decisions/_index.md) | Locked ADRs. Accepted files are immutable |

## Learnings

| File | What it answers |
|---|---|
| [learnings/_index.md](learnings/_index.md) | Debugging gotchas. Empty until an agent records one |

## Tech

| File | What it answers |
|---|---|
| [tech/stack.md](tech/stack.md) | Godot 4.7 typed GDScript + Compatibility renderer |
| [tech/clients.md](tech/clients.md) | Godot-only client ownership (web closed) |
| [tech/godot.md](tech/godot.md) | Agent-first typed GDScript, file/script scenes, live MCP |
| [tech/mcp.md](tech/mcp.md) | Script/batch-first MCP policy (Godot + Pixelorama) |
| [tech/performance-budget.md](tech/performance-budget.md) | Entity, projectile, and obstacle caps |
| [tech/smoke-test.md](tech/smoke-test.md) | Godot loop smoke and 15-suite QA verification |
| [tech/catalog.md](tech/catalog.md) | Items, skills, vessels, entities, stages, obstacles JSON |
| [tech/sprites.md](tech/sprites.md) | Godot spritesheets, UI/env atlases, icons, pickups |
| [tech/pixelorama-mcp.md](tech/pixelorama-mcp.md) | Agent art in Pixelorama (MCP :7373) |
| [tech/audio.md](tech/audio.md) | Playlists, SFX pool, spatial falloff, pause overlay |

## Archived release docs (legacy web demo)

| File | Status |
|---|---|
| [itch-io-release-plan.md](itch-io-release-plan.md) | Archived: legacy Phaser itch.io demo plan |
| [gx-kong-promo.md](gx-kong-promo.md) | Archived: legacy Phaser GX.games + Kongregate promo packs |
| [../changelog/README.md](../changelog/README.md) | Player-facing updates |

## Godot workflow

Read [tech/godot.md](tech/godot.md), [tech/mcp.md](tech/mcp.md), and `Godot/AGENTS.md` before touching `Godot/`. Engine skills live in `.agents/skills/godot-*` (nodes, physics, UI). Edit `.tscn` / `.tres` / `.gd` directly or via headless `EditorScript` (`godot --headless --script`). Reserve MCP `godot-mcp-pro` (`.cursor/rules/godot-mcp.mdc`) for live editor/game state, console/debugger errors, and screenshots.
