---
type: decision
id: "0014"
date: 2026-11-12
status: accepted
updated: 2026-12-10
tags: [mobile]
supersedes:
superseded_by:
---

# Mobile is post-Steam

## Context

Touch is a later device on the same action map ([0013-input-actions.md](0013-input-actions.md)). A mobile store page and auto-aim-for-phones would fork verb A ([0001-aimed-primary.md](0001-aimed-primary.md)).

## Decision

Mobile waits until after Steam. Godot UI uses `Control` anchors and `DisplayServer.GetDisplaySafeArea()` now so touch can plug in later. itch "Mobile friendly" stays off. Verb A stays player-aimed on touch.

Owner: [future.md](../design/future.md).

## Consequences

Do not schedule a mobile store page from this lock. Touch is another InputMap device (virtual stick + aim) when that work is named.

## Alternatives considered

- **Mobile in v1.** Out of scope.
- **Auto-fire on primary to make phones work.** Rejected. Verb A stays aimed.
- **itch "Mobile friendly" on.** Stays off until a real touch path exists.
