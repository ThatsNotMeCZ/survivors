---
type: decision
id: "0005"
date: 2026-11-11
status: accepted
updated: 2026-12-10
tags: [combat, physics]
supersedes:
superseded_by:
---

# Bosses collide with pillars

## Context

Pillars break edge-kiting and eat bolts ([anti-idle.md](../design/anti-idle.md)). Bosses that ignore pillar collision can pin the player against stone.

## Decision

Bosses collide with pillars. Pillars push bosses out the same way they push fodder and the player.

Owner: [combat.md](../design/combat.md).

## Consequences

`pillar` is solid versus player, fodder, elites, and bosses. Obstacle numbers live in catalog JSON.

## Alternatives considered

- **Bosses phase through pillars.** Reverted. It let a boss crush the player into stone.
