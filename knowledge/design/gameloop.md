---
type: design
status: active
updated: 2026-12-10
tags: []
---

# Gameloop

Target production run: 15-20 minutes (~6 min/stage). Live Godot loop runs compressed chamber clocks for iteration across **4 main chambers + 3 special chambers** ([0016-expanded-chambers-and-special-stages](../decisions/0016-expanded-chambers-and-special-stages.md)).

Difficulty coefficient scales with both time and stage transitions (`loop.json` `difficulty`): `1 + runTime * 0.002 + stageGen * 0.12` (plus optional **Ascension Seals** rank scaling `0.12` per tier). Enemy speed scales by `0.035` per coefficient above 1.

## Shell (Godot Control scenes)

All menus, HUD, and overlays are Godot `Control` scenes under `Godot/hermetic-rifts/scenes/ui/` using `tr("KEY")` localization (`locale/en.csv`) and `UiAtlas` textures (`assets/ui/`):

- **Main Menu** (`main_menu.tscn`, `src/ui/main_menu.gd`): Title **Hermetic Rifts**, authored Transmutation Circle shader (`cinder_circle.gdshader`), left pillar navigation (**Commence Transmutation**, **The Archives**, **Alchemist's Desk**, **Quit**).
- **The Hall** (`hall.tscn`, `src/ui/hall.gd`): Vessel lobby for all 4 vessels (locked vessels show `??? · SEALED` and their unsealing rite), `hall_backdrop.gdshader` + animated vessel preview, right-side dossier with 24px stat icons (`icon-*`) and `4×2` stacked **A/B skill selector** per slot (locked B-skills or sealed vessels show `icon-lock`), **The Crucible** meta-upgrade modal (`src/ui/crucible_modal.gd`), **Daily Rite** UTC `YYYY-MM-DD` seed toggle, and **Commence** CTA (`btn-cta`).
- **The Archives** (`archives.tscn`, `src/ui/archives.gd`, `archives_content.gd`): Full-screen codex with 5 tabs: **I. Rites of Motion**, **II. Chronicles**, **III. Bestiary** (17 entities, 112×148 tiles), **IV. Reliquary** (26 items with rarity filters and unlock gates), **V. Ledger** (`user://records.v1.json`, personal bests, per-vessel and per-chamber records, recent runs, 2-step purge). Unseen entries display as `???`.
- **Alchemist's Desk** (`desk.tscn`, `src/ui/desk.gd`): 700px parchment modal with 4 tabs: **Display** (Windowed / Borderless / Exclusive, Monitor, Resolution, VSync, FPS cap with 15s Keep/Revert safety confirmation), **Audio** (Master / SFX / Music / Mute), **Visual** (Screen Shake, Reduce VFX), and **Controls** (live keyboard/mouse action rebinding + Reset to Default). Persists to `user://settings.v1.json`.
- **Play HUD** (`hud.tscn`, `src/ui/hud.gd`): Top-center objective banner (`hud-objective`), top-right run timer + chamber + scrolling difficulty slider (`hud-timer`), bottom-left circular alchemical flask HP well + numeric HP + Overheat arc + thin XP bar + level (`hud-flask`), bottom-center 4 skill slots with cooldown sweeps (`hud-skill-dock`), bottom-right 6-column 32px item grid with stack counts (`hud-inventory`).
- **Pause** (`pause.tscn`, `src/ui/pause.gd`): Triggered via `Esc` or `P` (`phase == "play"`). Freezes sim, plays chill overlay music over ducked stage bed. Displays **Resume Sequence**, **The Archives**, **Settings**, **Abandon Vessel** (and **Seal the Working** once Frost Emperor falls), plus run summary and 340px inventory panel with parchment hover tooltips.
- **Level-up** (`levelup.tscn`, `src/ui/levelup.gd`): Pauses sim and presents 3 hermetic tablets (Common/Uncommon/Rare/Lunar rarity frames) filtered to unlocked items. Requires **holding click or `confirm` for 1.0s** (`HOLD_DURATION = 1.0`) to prevent accidental picks. Supports Crucible-granted **Reroll [R]**, **Lock**, and **Banish** actions.
- **Run end / Recap** (`recap.tscn`, `src/ui/recap.gd`): **Vessel Shattered** (defeat) or **Transmutation Complete** (victory). Displays run time, level, coefficient, kills, bosses, damage, Essence earned, **Cycle**, inventory with tooltips, and **Discoveries & Archives** unlocked during the run. Includes **Copy Summary**, **Run Again**, and **Return to Hall**.

## Chamber progression and portals

```mermaid
flowchart LR
  S1["1. Cinder Yard (Cinder Heart)"] -->|default or obelisks| S2A["2A. Rime Dock (Frost Sovereign)"]
  S1 -->|25% chance or all obelisks done| S2B["2B. Putrid Conservatory (Viridian Alchemist)"]
  S2A --> S3["3. Fulmination Foundry (Voltaic Regent)"]
  S2B --> S3
  S3 --> S4["4. Glacial Tomb (Frost Emperor)"]
  S1 & S2A & S2B & S3 -->|flawless hold secret portal| AV["Aether Vault (Philosopher's Catalyst)"]
  AV -->|"return portal"| S2A & S3 & S4
  S4 -->|"Silver Portal / F"| VIC["Transmutation Complete"]
  S4 -->|"Gold Ouroboros Portal"| S1
  S4 -->|"Crimson Portal (Catalyst + Lunar)"| PMC["Prima Materia Core (Arch-Alchemist)"]
  PMC -->|"True Ending Portal"| VIC
```

Stage clocks in `Godot/hermetic-rifts/data/catalog/loop.json`:

| Chamber | Role | First Elite | Hold Duration / Radius | Seal Guardian |
|---|---|---|---|---|
| `cinder-yard` | Main 1 | 45s | 32s / r=160 | Cinder Heart |
| `rime-dock` | Main 2A | 40s | 36s / r=150 | Frost Sovereign |
| `putrid-conservatory` | Alternate 2B | 40s | 36s / r=150 | Viridian Alchemist |
| `fulmination-foundry` | Main 3 | 34s | 40s / r=150 | Voltaic Regent |
| `glacial-tomb` | Main 4 | 28s | 44s / r=140 | Frost Emperor |
| `aether-vault` | Hidden (flawless hold) | 10s | 28s / r=140 (3 waves) | Viridian Alchemist |
| `prima-materia-core` | True Ending | 12s | 30s / r=150 | The Arch-Alchemist |

*(Note: `world.demo_mode` seals the working after Stage 2 (`rime-dock` / `putrid-conservatory`) for short demo builds.)*

## One chamber beat-by-beat

1. **Drop and explore.** Circular arena (`arenaRadius: 2500`, `viewZoom: 2.2`). Seeded placement generates `48` typed props, `26` hazards, `30` volatiles, `12` Alchemical Vents, `2-3` Siphon Obelisks, plus optional Sealed Monolith (`35%` chance) and Mercury Geode (`30%` chance). The Transmutation Circle spawns at `minDistFromCenter: 1200 .. maxDistFromCenter: 2400` and is active from stage start (`teleporterAt: 0.0`), discovered within `340` px (no guiding arrow before discovery; arena-wide floor cracks guide the eye).
2. **Director pressure.** Spends credits on fodder packs (3-6), ranged variants (`22-30%`), Astral Watchers / Aether Hexers (`maxSpecialists: 6`), and elite mutations (`maxElites: 8`, capped at `3` pre-activation; rolls across `noxious`, `shielder`, `burn`, `chain_lightning`).
3. **Level-ups and Crucible economy.** Enemies drop Mercury Drops (`xpBase: 22`, `xpGrowth: 1.22`) and **Essence Crystals** (`essenceEconomy` in `loop.json`). Essence spent between runs in **The Crucible** (`crucible_upgrades.json`) unlocks persistent upgrades: `divination-reroll`, `exorcism-banish`, `fixation-lock`, `distillation-attunement`, `tonic-buffer`, `bellows-valve`, and `ascension-seals`.
4. **Transmutation Circle Hold.** Stand inside the ring and press `E` to begin charging. Progress decays outside (`0.12/s`). Ritual tiers trigger at `0.33`, `0.66`, and `1.0` with credit surge waves (`18` and `28` credits) and `1.2x` elite cap. Holding without stepping out (`flawlessGrace: 0.35s`) earns a **Flawless Hold**, opening the secret portal to **Aether Vault** (`Stages 1-3`). Full charge triggers **Circle Rupture** (`0.14s` hitstop, `720` knockback impulse shoving/stunning non-bosses).
5. **Seal Guardian duel and Rifts.** Boss emerges at the Circle center (`0.85s` emerge animation) and Director credit spawns halt immediately. Slaying the Guardian opens Rifts (`portalRadius: 70`, `portalHold: 1.0s` interact `E`). After Glacial Tomb: silver portal (Seal the Working), gold **Ouroboros** portal (Cycle II back to Cinder Yard keeping inventory, XP, and `runTime`), or crimson portal to **Prima Materia Core** if holding `philosophers-catalyst` + any Lunar relic.

## Daily Rite

Hall toggle. On: `runSeed = hash("daily:" + UTC YYYY-MM-DD)` drives obstacle layout, Transmutation Circle coordinates, and level-up tablet order. Director and combat RNG remain unseeded so runs stay reactive. Off: random seed, printed on the recap.

## Stage wipe (`begin_stage`)

`SimLoop.begin_stage` clears enemies, gems, lore drops, projectiles, zones, boss hazards, and all obstacle/vent/obelisk/monolith state, then generates a fresh circular layout for the incoming biome.

## Death / win

HP to 0 -> vessel plays `dead` frame while the arena ticks for `deathLinger` (`2.0s`), then **Vessel Shattered** recap. Victory via silver/true-ending portal or `F` / pause **Seal the Working** -> **Transmutation Complete** recap with newly unlocked Bestiary/Reliquary entries and `Copy Summary`.
