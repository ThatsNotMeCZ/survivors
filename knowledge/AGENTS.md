# Agent guide

Durable design and tech memory for humans and agents. All active code lives in `Godot/hermetic-rifts/` (Godot 4.7 typed GDScript). The legacy Phaser client in `web/` is permanently closed and archived ([0015-godot-only-close-web](decisions/0015-godot-only-close-web.md)). Repo-local commands stay in the root `AGENTS.md` and `Godot/AGENTS.md`. Cross-cutting truth lives here.

## Layout

| Folder | Holds | Naming |
|---|---|---|
| `design/` | What the game is, combat, loop, anti-idle, future contracts | kebab-case topic (`combat.md`) |
| `tech/` | Client, stack, catalog, sprites, audio, MCP, smoke | kebab-case topic (`godot.md`) |
| `decisions/` | ADRs. Accepted files are immutable | `NNNN-kebab-title.md` |
| `learnings/` | One gotcha per note | kebab-case symptom |
| `templates/` | `decision.md` and `learning.md` | fixed names |
| root | Archived web release notes (`itch-io-release-plan.md`, `gx-kong-promo.md`) | kebab-case |

`README.md` indexes every living note. The matching `design/` or `tech/` file is the spec.

## Reading

1. Open `README.md`, then the file that owns the topic.
2. For a locked choice, open `decisions/_index.md` and the ADR it lists.
3. Notes with `status: superseded` or `archived` are history. Follow the replacement link.

An ADR records the choice. The matching design or tech file owns the full rule. If they disagree, the ADR is the lock: update the owner file, or write a superseding ADR after approval.

## Where notes go

- **Design change -> the owner in `design/`.** Update it in the same change as the code. `combat.md`, `gameloop.md`, `anti-idle.md`, `concept.md`, `style.md`, `future.md`.
- **Client, catalog, MCP, sprites, audio, smoke -> the owner in `tech/`.** Same change as the code.
- **Non-obvious, reusable debugging lesson -> `learnings/`.** Symptom, cause, fix, path to the code.
- **Choice between real alternatives, approved by the user -> ADR in `decisions/`.** Next free id is one above the highest `NNNN`.
- **Undocumented rule found in code -> update the relevant `design/` or `tech/` file.** If it was a locked choice, that update needs a new ADR.

Do not keep lore only in chat. Do not add a second copy of a rule in a new file beside the owner.

## Autonomy

- Write `learnings/` notes, `design/` / `tech/` updates, and `_index.md` lines **without asking**. Say what you wrote in the reply.
- ADRs and any restructure (new folders, renames, moves, convention changes) **need user approval first**.

## Frontmatter

Every note except `README.md`, `AGENTS.md`, `_index.md`, and templates:

```yaml
type: design | tech | decision | learning | release
status: draft | active | superseded | archived
updated: YYYY-MM-DD
tags: []
```

| Type | Extra fields | `status` values |
|---|---|---|
| decision | `id` (4-digit string), `date`, `supersedes`, `superseded_by` | `proposed \| accepted \| superseded` |
| learning | `symptom` (one greppable line) | common values |

## Hygiene

- Start a new ADR or learning from `templates/<type>.md`. Fill the title and dates yourself.
- Bump `updated` on every edit.
- Add or refresh the note's line in `README.md` (design, tech, release) or in the folder `_index.md` (decisions, learnings): `- [slug](slug.md) - one-line summary`.
- Never delete a note. Set `status: superseded` or `archived` and link the replacement.
- Never rewrite an accepted ADR. Write a new one that supersedes it.

## Diagrams

- Use Mermaid, inline in the note it explains. No image exports, no separate diagram files.
- Pick the type by purpose: `flowchart` (loop, progression), `stateDiagram-v2` (phases), `sequenceDiagram` (input to sim).
- Keep each diagram small, roughly 8 nodes. When the facts in a note change, update its diagram in the same edit.

## Limits

- No secrets, tokens, or `.env` values.
- Reference code by repo path (`Godot/hermetic-rifts/src/...`). Do not paste code into notes.
- One concept or fact per learning or ADR. Design and tech files may cover a whole system.
