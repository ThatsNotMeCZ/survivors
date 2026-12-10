---
type: decision
id: "0010"
date: 2026-11-12
status: accepted
updated: 2026-12-10
tags: [loc, godot]
supersedes:
superseded_by:
---

# Localization is Godot only

## Context

Player-facing copy exists in two trees. Web already prints English from catalog JSON and HUD strings. Godot needs a loc path from day one so extra languages can plug in later ([future.md](../design/future.md)).

## Decision

Godot player-facing copy goes through `locale/*.csv` and `tr("KEY")`. Web stays English in TypeScript and JSON. Web does not get an i18n pass in this slice.

Owner: [future.md](../design/future.md), [clients.md](../tech/clients.md).

## Consequences

Literal English in Godot UI or sim is a bug. CSV header is `keys,en`. Extra language columns wait. Phaser keeps reading `name` / `lore` / `title` in English.

## Alternatives considered

- **i18n on both clients in this slice.** Doubles the web freeze and the catalog schema.
- **Hardcoded English in Godot.** Blocks later `cs` (and other) columns.
