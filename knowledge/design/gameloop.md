---
type: design
status: active
updated: 2026-12-10
tags: []
---

# Gameloop

Target run: 15–20 minutes. Production clocks stay ~6 min/stage. **Live slice: 3 stages + finale boss**, clocks compressed for playtests.

Difficulty coefficient rises with time, not with a flat spawn-more curve: `1 + runTime * perSecond` (`stageBonus` 0). `perSecond` is **0.0026** so a straight Stage 1 circle rush stays Dormant; lingering or future side objectives still buy Stirring. Numbers live in `web/src/data/loop.json`.

## Shell

Web HUD, pause, level-up, and menus are HTML overlays in `web/src/ui/` (not Phaser text). Godot rebuilds the same screens as Control nodes plus loc keys ([future.md](future.md)); it does not load this HTML. Phaser starts after **Start Transmutation** from The Hall. `/?smoke=1` is the GPU smoke scene (no hall). `/?dev=1` skips the hall and auto-starts a run. Headless loop smoke (`bun run smoke:loop`) never opens a menu.

Two menu screens, then the run:

- **Main menu** (`#main-menu`): title **Hermetic Rifts**. Left pillar (Archives / Alchemist's Desk), center authored Transmutation Circle (`web/src/ui/cinder-circle.ts`), **Commence Transmutation**. Enter opens The Hall.
- **The Hall** (`#hall`): vessel lobby — left vessel portraits (locked vessels print **??? · SEALED**), center WebGL hall backdrop (`web/src/ui/hall-backdrop.ts`) + 32px vessel preview, right dossier + 4 skill tooltips. CTA: **Commence Working** (or **Vessel Sealed** if the inspected vessel is locked). **Daily Rite** toggle (UTC `YYYY-MM-DD` seed) sits above the CTA. Hall back returns to the main menu.
- **The Archives** (`#archives`): standalone full-screen codex & ledger from the Main Menu and Pause Screen. 5 tabs: **I. Rites of Motion** (controls + 3 loop beats: Distillation / Convergence / Guardian — no director manifesto, no chamber-prop encyclopedia), **II. Chronicles** (Great Work / Vessels & Arts / The Three Chambers; world fiction only, no Law of Exchange), **III. Bestiary** (10 entities), **IV. Reliquary** (13 items, rarity filters, unlock gates), **V. Ledger** (`localStorage` `'survivors.records.v1'`, personal bests, per-vessel & per-stage breakdowns, recent **10** runs, 2-step Purge Ledger). Unseen names print as **???**.
- Vessel dossier: display name, title, lore, skill icons with hover hooks. Locked vessels show the unsealing rite instead of lore. No raw ids.
- Pause: Esc **or P** during `phase === 'play'` while the overlay is hidden. Copy: **Simulation Paused** · Resume Sequence · The Archives · Settings · Abandon Vessel. After Frost Emperor, pause also shows **Seal the Working**. Body shows run summary + inventory strip (32px icons + stack counts; empty copy **No augmentations bound yet.**). Hover or focus on a chip opens a parchment tooltip at the cursor (name, hook lines, lore). Recap inventory chips use the same tooltip. HTML `window` capture keydown owns Escape and P (`key`/`code`); Phaser does not bind them. `preventDefault` so the browser does not consume Esc / Space / arrows (itch iframe). Nested pause screens (settings dialog, archives, abandon confirm) back out first. Level-up and recaps swallow Esc. Resume with Esc, P, or Resume Sequence. Sim does not step, including nested pause screens. Music: map bed keeps playing (ducked) plus the shared chill overlay — `knowledge/tech/audio.md`. Tab blur / `visibilitychange` auto-pauses an unpaused run. Web settings: **Fullscreen Chamber** (browser toggle). Godot Alchemist's Desk: Display Mode (Windowed / Borderless / Exclusive), Monitor, Resolution, VSync, Frame Rate Limit — persisted in `user://settings.v1.json`, applied on boot; mode/monitor/resolution confirm for 15s.
- Cursor: Web hides the OS pointer (`cursor: none`) during an unpaused run (`data-play=1` + overlay hidden) and shows it again on hall, pause, settings, archives, vessel, level-up, abandon, and recaps. Godot keeps an authored OS cursor: `cursor_pointer` in menus, `cursor_aim` / `cursor_aim_active` during an unpaused run. Aim is mouse position (or right stick). Godot draws no world-space reticle. No orbiting weapon sprite around the player. No pointer lock.
- Level-up: 3 hermetic tablets (rust/copper/silver/cyan rarity) as **96px** pixel icons + key 1–3. Name, green/red hooks, rarity, and lore live **on the card**. Keys 1–3 still pick. Backdrop `blur(4px) brightness(35%)`. Same pick pipeline. Locked items never appear in the offer.
- Boss intro sting + stage interstitial: HTML title cards, do **not** pause combat. Skipped when `smoke` or `dev` is set.
- Death: **Vessel Shattered**. Victory: **Transmutation Complete** (opt-in after Frost Emperor via **F** / Seal the Working). Recap: time, level, coefficient, kills, bosses, damage, essence, **Cycle**, inventory, **Discoveries & Archives** (new unlocks this run). **Copy Summary [C]** dumps a pasteable ledger line including `Cycle: II · Chamber: …` and `Seed: #A4F9`. Run again [Enter] or Return to Hall [Esc]. Web is `#runend-view` in `web/src/ui/`; Godot is `scenes/ui/recap.tscn` with the same kicker/title/stats/actions contract.

## Slice clocks (v1 demo)

| Beat | Stage 1 Cinder Yard | Stage 2 Rime Dock | Stage 3 Glacial Tomb |
|---|---|---|---|
| First elite | 25s | 18s | 14s |
| Teleporter on | 55s | 50s | 50s |
| Hold | 20s (r=160) | 22s (r=150) | 25s (r=140) |
| Boss | Cinder Heart | Frost Sovereign | Frost Emperor (Ouroboros gate) |

Production clocks stay ~6 min/stage, teleporter ~minute 4, hold ~60s. Change JSON only.

## One stage

1. Drop. Kite fodder (Mercury Drops / Essence; authored pickup sprites retained through attract and collect in Godot). On Godot, the Transmutation Circle is visible from stage start (`ready`), so the top-center objective bar stays hidden until charging begins (web HUD still shows **The Seal Manifests** with a fill %). Godot expands the circular arena to radius 3000 (6000x6000 diameter, `viewZoom` 2.2) with scaled director spawn distances (`spawnMin` 920, `spawnMax` 1800) and obstacle keep-outs (`rimPad` 280, `playerKeepOut` 400, `teleporterKeepOut` 460, `minSpacing` 240). Web keeps 2560x2560 until synced. Obstacles placed at stage init on Godot: **48 typed props, 26 hazards, 30 volatiles, 12 vents, 2-3 obelisks** (plus up to 8 dynamic acid pools).
2. Level-ups: HTML overlay on web, Control overlay on Godot; pick 1 of 3 item hooks plus lore (Godot requires holding click/confirm for **2.0s** to prevent accidental picks). Pause sim. Offer is filtered to **unlocked** items. Crucible upgrade costs in Godot `crucible_upgrades.json` start at 30-60 essence at rank 1 so a short ~30-essence run buys at most one cheapest rank-1 upgrade.
3. Director spends credits on fodder packs, snipers, and (after `firstEliteAt`) elite mutations. ~22% of fodder spawns are ranged spitters (`stage.ranged`; Glacial Tomb 0.28). Overheat builds on primary fire (HUD flask arc displays heat; Godot omits any world-space aura on the vessel while keeping Critical Vent and backfire intact).
4. Teleporter on (player-facing: Transmutation Circle). Coords are **reserved at stage start** (`minDistFromCenter` 1200, `maxDistFromCenter` 2400 on Godot) so obstacle keep-out can run. Charge only while inside the circle; on Godot, no waypoint arrow points to the ring (HUD objective copy guides search), and charging spreads arena-wide floor cracks across the arena. Both Circle Rupture at full charge and Overheat Backfire shove and briefly stun all living non-boss enemies within radius (fodder, specialists, and elites; bosses immune).
5. Stage boss duel. On Godot, the stage boss spawns at the Transmutation Circle center (`(teleporter_x, teleporter_y)`) with a 0.85s emerge animation (`EMERGE_DURATION`) before AI and contact damage activate. Spawning the boss immediately halts Director credit spawns (no new fodder, spitters, snipers, or elites). Living enemies finish naturally. Each Seal Guardian commands the arena with a unique ranged kit: Cinder Heart (lava floor), Frost Sovereign (CC + light mite brood), Frost Emperor (pulse + laser trails, no adds). HUD: `Slay the [Boss Name]`. Slaying the boss opens **Descend the Rift** (stand in the portal, press interact / **E**, r=70) to the next biome. After Frost Emperor the gate is gold (**Descend the Ouroboros**): press **E** to enter **Cycle II** (Cinder Yard, inventory / XP / `runTime` kept, `stageGen` continues) or press **F** / pause **Seal the Working** for victory. Leftover lore drops auto-collect on seal and on cycle wrap. Coefficient stays `1 + runTime * perSecond` (`perSecond` 0.0026, `stageBonus` stays 0).

## Daily Rite

Hall toggle. On: `runSeed = hash('daily:' + UTC YYYY-MM-DD)` — same day, same obstacle layout, Transmutation Circle, and level-up offer order. Off: random seed, still printed on the recap. Director/combat RNG is not seeded.

## Obstacle placement (stage init)

Seeded placer (`web/src/sim/obstacles.ts`). Fail by skipping leftovers, never overlap.

Keep-out:

1. ≥160px from arena walls (pass behind pillars). Walkable pad also subtracts `world.borderInsetX` 21 / `borderInsetY` 34.
2. ≥200px from player spawn.
3. Pillars and hazards ≥230px from the reserved Transmutation Circle center (Hold r=160 Cinder / 150 Rime / 140 Glacial stays clear). Volatiles ≥200px so they do not sit on the ring.
4. ≥190px center-to-center between any two obstacles.

## Stage wipe

`beginStage` clears enemies, gems, lore drops, projectiles, zones, boss hazards, **and all obstacle state**, then re-places obstacles for the new biome. Same reset as the rest of the world.

## HUD

HTML overlay, not Phaser text. Top center gold objective banner (Hold fills with pulsing gold). Top right single `hud-timer` run panel (atlas chrome): rift clock + stage line, then RoR2-style scrolling difficulty slider (Dormant → Stirring → Tempered → Calcined → Volatile → Cataclysm in Resurrect 64 palette). Bottom left alchemical flask HP + numeric + thin XP line and level. Bottom center 4 skill slots (ready / cooldown sweep / i-frame flash). Bottom right **32×32** item grid (6 columns, stack count on every chip). Biome tint is subtle (Cinder warmer, Rime/Glacial colder). FPS stays behind `?debug=1` or F3. Palette tokens live in `web/src/ui/theme.css`.

## Director (RoR2, not VS)

Spends a credit budget. Spawns enemies in localized clusters (pack size 3–6 normal entities). Every spawn roll has a difficulty-scaled chance to mutate into an Elite (pack size **1**; `eliteGroupSizeMin/Max` 1). Any non-boss enemy (Mite, Spitter, Sniper, Warden) can roll the Elite modifier and then split **50/50 Shielder vs Noxious**. Before the teleporter appears, living elites are capped at 1; during Hold the cap is `maxElites` (6). Elite mutations cost `eliteCostMul` × base (3×). Fodder is texture and XP, tightly capped (`maxFodder` 24). Soft living cap stays in `knowledge/tech/performance-budget.md`. Director **does not spend** while `bossSpawned` or `bossDefeated`.

## Level-up (VS)

XP gems (Mercury Drops). Pause via **HTML overlay**, pick 1 of 3. Fast dopamine stays: first level is ~8–12s of farming, not four mites. Curve in `loop.json`: `round(xpBase * xpGrowth^(level-1))` with **xpBase 32**, **xpGrowth 1.30** (level 1 = 32 XP, Ember Mite = 3 → ~11 mites). The pick must not be a screen-clear. Unlocked-only pool; if that pool is empty the draft falls back to every item.

## Death / win

HP to 0 → vessel plays a `dead` still while the arena keeps ticking for `deathLinger` **2.0s**, then **Vessel Shattered** overlay (restart or menu). Frost Emperor dead → gold Ouroboros gate. Seal the working → **Transmutation Complete**. Recap also lists unlocks earned this run.
