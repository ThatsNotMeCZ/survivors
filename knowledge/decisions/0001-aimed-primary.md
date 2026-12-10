---
type: decision
id: "0001"
date: 2026-10-20
status: accepted
updated: 2026-12-10
tags: [combat, anti-idle]
supersedes:
superseded_by:
---

# Aimed primary (verb A)

## Context

A run needs a player verb about every two seconds ([anti-idle.md](../design/anti-idle.md)). Three verbs were on the table: player-aimed primary (A), auto-aim with dash as the skill (B), and auto primary with aimed secondary and ultimate (C).

## Decision

Primary is player-aimed (mouse or aim vector). Primary never auto-fires. Touch and co-op keep this verb. Fall back to verb C only if browser aiming fails playtests.

Owner: [combat.md](../design/combat.md).

## Consequences

Gameplay binds `aim` as a vector and `fire_primary` as a held or pressed input. Screen-clear and orbital weapons stay off primary. Dash is a separate press skill.

## Alternatives considered

- **B: auto-aim, dash and position as the skill.** Weaker anti-idle. Rejected for v1.
- **C: primary auto, secondary and ultimate aimed.** Fallback if browser aiming fails playtests. Not the lock.
