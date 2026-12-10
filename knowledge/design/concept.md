---
type: design
status: active
updated: 2026-12-10
tags: []
---

# Concept - Stage Director

Title: **Hermetic Rifts**. Hybrid of Vampire Survivors **pacing** and Risk of Rain 2 **pressure**. Sole active client is Godot 4.7 in `Godot/hermetic-rifts/` ([0015-godot-only-close-web](../decisions/0015-godot-only-close-web.md)).

## Steal / leave

| | Take | Leave |
|---|---|---|
| Vampire Survivors | 15-20 min run, 1-of-3 draft every 30-45s, readable pixel sprites, fast snowball *feeling* | Full auto in all directions, screen-delete evolutions, empty infinite lawn |
| Risk of Rain 2 | Difficulty coefficient, monster director, elites, teleporter hold, movement as HP, items that change verbs | 3D, 100+ items, 20 survivors, co-op in v1 |

## Fantasy

Dark hermetic alchemy. You pilot a Vessel (**Homunculus**, **The Penitent**, **The Flagellant**, or **The Astromancer**) kiting failed transmutations inside sealed circular chambers. You aim your primary rite with mouse or stick. XP pickups are **Mercury Drops** (Essence). The hold objective is a **Transmutation Circle**; the exit is a **Rift**. The Hall, Archives, Crucible, and HUD always use player-facing hermetic names, never raw catalog ids.

Chamber props and hazards vary by biome (`Godot/hermetic-rifts/data/catalog/obstacles.json`):
- **Cinder Yard**: Obsidian Furnace / Slag Spire / Magma Crag, Slag Fissure, Brimstone Urn.
- **Rime Dock**: Frozen Bollard / Frost Crystal Spire, Brine Pool, Pressurized Rime Cask.
- **Putrid Conservatory**: Alchemical Trellis / Vitriol Spire, Vitriol Bog, Fermenting Flask.
- **Fulmination Foundry**: Copper Coil / Galvanic Slag Pylon, Voltaic Trench, Fulminate Leyden Jar.
- **Glacial Tomb**: Glacial Monolith / Glacial Ice Shard, Permafrost Crevasse, Volatile Ice Chunk.
- **Aether Vault**: Astral Obelisk / Astral Crystal Spire, Aether Rift Pool, Condensed Aether Vessel.
- **Prima Materia Core**: Philosopher's Column / Gilded Obsidian Crag, Prima Materia Well, Crucible Shard.

You are not watching a build win. You **move through** a horde that gets *meaner*, not just denser. Late run means fewer bodies, scarier elites, elemental surface reactions, vents, obelisks, and a point you must hold.

## Combat

Player-aimed primary (locked **A**; [0001-aimed-primary](../decisions/0001-aimed-primary.md)). WASD / action-mapped movement. Primary fire builds **Overheat** with a **Critical Vent** sweet spot and **Backfire** penalty. Secondary and Special elemental skills react with arena hazards (**Vitriol Flash** and **Shatter Frost**). You win by kiting, venting, triggering reactions, and prioritizing elites, not by standing in an orbital.

## Live state vs production stretch

Live in Godot (`Godot/hermetic-rifts/`):
- **4 playable Vessels**, each with **4 skill slots x 2 A/B variants** (32 skills across 16 effect types).
- **26 items** (12 unlocked from start, 14 gated behind run/chamber/combat achievements).
- **17 catalog entities** across 9 AI archetypes (`chase`, `ranged`, `sniper`, `cleaver`, `charger`, `hexer`, `spire`, `rift_warden`, `boss`), including **6 Seal Guardians** and the **Rift-Bound Warden** mini-boss.
- **4 elite affixes**: `noxious`, `shielder`, `burn`, and `chain_lightning`.
- **4 main chambers** (`cinder-yard` -> `rime-dock` -> `fulmination-foundry` -> `glacial-tomb`) plus **3 special chambers** (`putrid-conservatory` branch 2B, `aether-vault` flawless-hold secret chamber, and `prima-materia-core` true-ending chamber).
- **Arena mechanics**: Crucible meta-upgrades (7 tracks spent with persistent Essence), Alchemical Vents, Siphon Obelisks (`essence`, `reliquary`, `blood`), Sealed Monolith encounters, Mercury Geodes, and Daily Rite seeded runs.

Remaining production work:
- Stretching playtest chamber clocks toward full ~15-20 minute run pacing (~6 min/stage, ~60s hold).
- Gamepad right-stick aim, rumble, and prompt glyphs; additional localization columns; post-v1 online co-op ([future.md](future.md)).

Co-op is post-v1. The locked shape is online 2-4, one world, host authority ([0011-coop-host-authority](../decisions/0011-coop-host-authority.md)). Do not build local split-screen as a substitute.
