---
type: decision
id: "0012"
date: 2026-11-12
status: accepted
updated: 2026-12-10
tags: [workshop]
supersedes:
superseded_by:
---

# Workshop is data packs only

## Context

Steam Workshop is post-v1. Game scripts must stay in the shipped binary so a pack cannot run arbitrary code ([future.md](../design/future.md)).

## Decision

A pack may include JSON catalog patches, sprites, `locale` CSV, audio, and `mod.json` with `schemaVersion`. Reject `.gd`, `.cs`, `.dll`, and `.so` from Workshop. Validate patches against the same schema as `web/src/data/`.

Owner: [future.md](../design/future.md).

## Consequences

`IModSource` is local folder first, Steam later. Do not add a Steamworks dependency until a Steam build exists.

## Alternatives considered

- **Script mods (`.gd` / C# / native).** Rejected. Game code stays in the binary.
- **Steamworks in the itch slice.** No Steam build yet.
