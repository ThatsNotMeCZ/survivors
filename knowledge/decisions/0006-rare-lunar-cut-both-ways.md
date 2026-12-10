---
type: decision
id: "0006"
date: 2026-11-11
status: accepted
updated: 2026-12-10
tags: [items, anti-idle]
supersedes:
superseded_by:
---

# Rare and lunar cut both ways

## Context

Items must have hooks. A clean power-up on every rarity turns the draft into an AFK snowball ([anti-idle.md](../design/anti-idle.md)).

## Decision

Commons and uncommons are clean grafts. Only rare and lunar cut both ways (example: `+55%` damage, `-25%` max HP).

Owner: [anti-idle.md](../design/anti-idle.md). Catalog numbers live in `Godot/hermetic-rifts/data/catalog/`.

## Consequences

Draft cards show green and red hooks on rare and lunar. Locked items stay out of the offer until earned.

## Alternatives considered

- **Every rarity mixed upside and downside.** Commons would stop reading as grafts.
- **No downside items.** Removes the lunar/rare identity and the anti-idle hook.
