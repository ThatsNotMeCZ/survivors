---
type: decision
id: "0003"
date: 2026-11-11
status: superseded
updated: 2026-12-10
tags: [combat, director]
supersedes:
superseded_by: "0017"
---

# Elite affixes Shielder and Noxious

## Context

Elites are difficulty-as-quality ([anti-idle.md](../design/anti-idle.md)). The earlier knowledge snapshot listed Noxious only. Shielder is live on non-boss spawns.

## Decision

Shielder and Noxious are the slice affixes, 50/50 on any non-boss spawn. Extra affixes (burn, chain) stay future content. Do not add them to the slice.

Owner: [anti-idle.md](../design/anti-idle.md), [combat.md](../design/combat.md).

## Consequences

Director elite rolls pick one of two affixes. Standing still is punished by ward-break movement (Shielder) and contact slow plus corpse acid (Noxious).

## Alternatives considered

- **Noxious only.** Out of date once Shielder shipped.
- **Burn, chain, or more affixes in the slice.** Future content. Do not invent them here.
