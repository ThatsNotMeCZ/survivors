---
type: decision
id: "0002"
date: 2026-11-11
status: superseded
updated: 2026-12-10
tags: [loop]
supersedes:
superseded_by: "0016"
---

# Three chambers in the slice

## Context

The live demo is a compressed run, not the full production clocks. Agents were still reading a two-stage snapshot after Glacial Tomb shipped.

## Decision

The slice is three chambers: Cinder Yard, then Rime Dock, then Glacial Tomb. Remaining production work is clock stretch (~6 min per stage, hold ~60s). Do not add a fourth biome to the slice.

Owner: [gameloop.md](../design/gameloop.md).

## Consequences

Seal Guardians stay Cinder Heart, Frost Sovereign, Frost Emperor. Catalog, Archives, and director tables cover these three themes.

## Alternatives considered

- **Two-stage slice (Cinder + Rime).** Out of date once Glacial Tomb shipped.
- **A fourth biome in the demo.** Out of scope for the slice.
