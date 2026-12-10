---
type: decision
id: "0007"
date: 2026-11-12
status: superseded
updated: 2026-12-10
tags: [clients]
supersedes:
superseded_by: "0015"
---

# Dual client, itch stays Phaser

## Context

The itch HTML5 build already ships Phaser in `web/`. A native desktop client needs Godot. Two HTML5 ships would split the itch page and the catalog.

## Decision

Phaser in `web/` ships itch.io HTML5. Godot 4.7 typed GDScript in `Godot/hermetic-rifts/` is the native Steam and desktop sibling. itch stays Phaser. Do not ship a second HTML5 client.

Owner: [clients.md](../tech/clients.md).

## Consequences

Shared design lives in `knowledge/`. Catalog JSON uses one schema in both trees. Godot web export is possible; itch is not that build.

## Alternatives considered

- **Godot HTML5 on itch.** Rejected. itch stays the Phaser page.
- **Single client.** Drops either the live itch ship or the native sibling.
