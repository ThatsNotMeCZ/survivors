---
type: decision
id: "0017"
date: 2026-12-10
status: accepted
updated: 2026-12-10
tags: [combat, director]
supersedes: "0003"
superseded_by:
---

# Four live elite affixes

## Context

Decision `0003` limited the earlier slice to Shielder and Noxious elites while reserving Burn and Chain Lightning as future work. Both Burn and Chain Lightning are now implemented in `Godot/hermetic-rifts/src/sim/` and `loop.json`.

## Decision

Live elite mutations roll from all 4 affixes in `Godot/hermetic-rifts/data/catalog/loop.json`: `noxious`, `shielder`, `burn`, and `chain_lightning`.

Owner: [anti-idle.md](../design/anti-idle.md), [combat.md](../design/combat.md), [catalog.md](../tech/catalog.md).

## Consequences

- `burn` applies stacking burn DoT and drops short-lived fire trails as the elite moves.
- `chain_lightning` periodically telegraphs a 0.85s arc strike that can bounce to nearby targets and is dodgeable via movement or i-frames.
- Standing still is punished across ward regeneration (`shielder`), corpse acid pools (`noxious`), moving fire trails (`burn`), and telegraphed arc strikes (`chain_lightning`).

## Alternatives considered

- **Keep only Shielder and Noxious.** Out of date once Burn and Chain Lightning shipped in Godot.
