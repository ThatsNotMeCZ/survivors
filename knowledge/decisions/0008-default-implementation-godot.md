---
type: decision
id: "0008"
date: 2026-11-17
status: superseded
updated: 2026-12-10
tags: [clients, agents]
supersedes:
superseded_by: "0015"
---

# Default implementation is Godot

## Context

Two clients share one design. Unspecified prompts were landing in Phaser and forking the native client.

## Decision

Every implement, fix, change, or playtest prompt applies to Godot only, unless the user writes **web**, **Phaser**, **itch**, or **both clients**.

Owner: [clients.md](../tech/clients.md). Hard rule: `.cursor/rules/godot-default.mdc`.

## Consequences

Godot catalog numbers live in `Godot/hermetic-rifts/data/catalog/*.json`. A Godot-default number change edits that copy. Syncing `web/src/data/*.json` waits until the prompt names web or both.

## Alternatives considered

- **Default Phaser.** Leaves the native client stale on unnamed work.
- **Always edit both clients.** Doubles every unnamed change and fights the itch freeze.
