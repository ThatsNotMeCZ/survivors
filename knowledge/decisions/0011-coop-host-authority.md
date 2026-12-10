---
type: decision
id: "0011"
date: 2026-11-12
status: accepted
updated: 2026-12-10
tags: [coop, net]
supersedes:
superseded_by:
---

# Co-op is online 2-4, host authority

## Context

v1 is solo. Code that ships now must not block a later online co-op contract ([future.md](../design/future.md)). Verb A stays aimed; a second player does not unlock auto-aim ([0001-aimed-primary.md](0001-aimed-primary.md)).

## Decision

Post-v1 co-op is online 2-4 players, one world, host authority. Sim ticks `tick(state, frames, dt)` with `frames: Array[InputFrame]`. v1 may pass an array of length 1.

Owner: [future.md](../design/future.md).

## Consequences

Identity is `PlayerId` 0..3. Host runs sim; clients send input; host sends state. Director threat counts all living players. Magnet is per player. Sim owns RNG. Camera and HUD stay outside sim.

## Alternatives considered

- **Local split-screen.** Rejected as the co-op shape.
- **Lockstep.** Rejected as the net model.
- **`Game.Player` singleton and `Input.*` inside sim.** Blocks the `Array[InputFrame]` contract.
