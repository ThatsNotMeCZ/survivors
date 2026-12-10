---
type: decision
id: "0016"
date: 2026-12-10
status: accepted
updated: 2026-12-10
tags: [loop, stages]
supersedes: "0002"
superseded_by:
---

# Expanded four-chamber progression and special stages

## Context

The earlier three-chamber slice (`0002`) was superseded as `Godot/hermetic-rifts/` added a third main chamber before Glacial Tomb (`fulmination-foundry`) as well as alternate, secret, and true-ending chambers.

## Decision

The active chamber progression in `Godot/hermetic-rifts/data/catalog/loop.json` and `stages.json` consists of 4 main chambers (`cinder-yard` -> `rime-dock` -> `fulmination-foundry` -> `glacial-tomb`) plus 3 special chambers (`putrid-conservatory` as alternate chamber 2B, `aether-vault` via flawless-hold secret portal, and `prima-materia-core` via crimson true-ending portal after Glacial Tomb). Clearing `glacial-tomb` opens silver victory (Seal the Working), gold Ouroboros (Cycle II), and conditional crimson portals.

Owner: [gameloop.md](../design/gameloop.md), [catalog.md](../tech/catalog.md).

## Consequences

- Main Seal Guardians are Cinder Heart, Frost Sovereign, Voltaic Regent, and Frost Emperor, plus Viridian Alchemist (Putrid Conservatory / Aether Vault) and The Arch-Alchemist (Prima Materia Core).
- `stages.json`, `obstacles.json`, `entities.json`, Archives, and audio playlists cover all 7 chambers.

## Alternatives considered

- **Stay at three fixed chambers.** Out of date once Fulmination Foundry and special chambers shipped in Godot.
