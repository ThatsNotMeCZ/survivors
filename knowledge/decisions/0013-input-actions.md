---
type: decision
id: "0013"
date: 2026-11-12
status: accepted
updated: 2026-12-10
tags: [input, godot]
supersedes:
superseded_by:
---

# Gameplay reads actions from day one

## Context

Keyboard, mouse, gamepad, and later touch must fill the same sim inputs. Scancodes in sim block rebind and extra devices ([future.md](../design/future.md), [combat.md](../design/combat.md)).

## Decision

Gameplay reads actions, not scancodes. Canonical actions: `move`, `aim`, `fire_primary`, `fire_secondary`, `utility`, `special`, `pause`, `confirm`, `back`. Godot maps devices onto those actions from the first playable scene. Rebind UI waits.

Owner: [future.md](../design/future.md).

## Consequences

`move` and `aim` are vectors. Keyboard/mouse and a gamepad right stick both fill `aim`. Phaser may keep WASD + mouse. Action names stay stable when rebind UI lands.

## Alternatives considered

- **Scancodes in sim.** Blocks gamepad and rebind.
- **Rebind UI in this slice.** Deferred. The action map still ships now.
