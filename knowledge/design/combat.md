---
type: design
status: active
updated: 2026-12-10
tags: []
---

# Combat (locked)

Verb: **A - player aims primary.** ([0001-aimed-primary](../decisions/0001-aimed-primary.md))

Gameplay reads canonical **actions** (`move_left`, `move_right`, `move_up`, `move_down`, `fire_primary`, `fire_secondary`, `utility`, `special`, `interact`, `pause`, `confirm`, `back`) mapped in `Godot/hermetic-rifts/src/input/device_map.gd` and rebindable in **Alchemist's Desk -> Controls**. `aim` is a world-space vector derived from the mouse cursor (right-stick gamepad aim planned in [future.md](future.md)).

Default keyboard/mouse bindings:

| Bind | Action | Behavior |
|---|---|---|
| WASD | `move_*` | 8-way movement |
| Mouse | `aim` | World cursor target |
| Hold LMB | `fire_primary` | Aimed primary rite (builds Overheat) |
| RMB | `fire_secondary` | Aimed secondary rite (press) |
| Shift / Space | `utility` | Dash or defensive utility (press) |
| Q | `special` | High-impact special rite (press) |
| E | `interact` | Activate Transmutation Circle, Siphon Obelisks, or enter Rifts |
| F | `seal` | Seal the Working after Frost Emperor (or use Pause / Silver portal) |
| Esc / P | `pause` | Freeze sim, open Pause overlay |

Primary never auto-aims and never fires without held/pressed input. Screen-clear and orbital passive weapons are banned on primary.

Dash utilities grant i-frames that skip **contact damage, enemy projectiles, and floor hazards**, and disable body separation during the dash so the player can cut through packs. Defensive B-slot utilities (`parry`, `censure-bell`, `iron-bulwark`, `celestial-swap`) offer counter/mitigation alternatives per vessel.

## Vessels and A/B skill loadouts

All 4 vessels carry 4 slots with selectable A/B skills in The Hall (`Godot/hermetic-rifts/data/catalog/survivors.json`, `skills.json`):

| Vessel | Unlock | Primary (A / B) | Secondary (A / B) | Utility (A / B) | Special (A / B) |
|---|---|---|---|---|---|
| **Homunculus** (`runner`) | Default | Ignis Bolt / Twin Ember | Piercing Aether / Prism Lance | Phase Step / Quicksilver Parry | Crucible Cull / Mercurial Tempest |
| **The Penitent** (`penitent`) | Slay Frost Sovereign in Rime Dock | Censer Lob / Incense Flail | Brimstone Line / Salt Sigil | Ash Step / Censure Bell | Condemnation Tether / Penitent Pyre |
| **The Flagellant** (`flagellant`) | Slay Cinder Heart 10 times | Crucible Cleave / Cinder Flail | Slag Harpoon / Molten Brand | Furnace Rush / Iron Bulwark | Calcinatio Slam / Kiln Overdrive |
| **The Astromancer** (`astromancer`) | Slay 3 Seal Guardians in one working below 10% HP | Argent Lance / Starlight Dart | Prism Refraction / Lunar Orb | Aether Blink / Celestial Swap | Solar Convergence / Astral Collapse |

Implemented skill effect types (`src/sim/sim_skills.gd`, 16 types): `projectile`, `dash`, `self-slow`, `delayed-strike`, `slow-line`, `tether`, `melee-arc`, `harpoon`, `calcinatio-slam`, `prism`, `solar-beam`, `parry`, `censure-bell`, `iron-bulwark`, `celestial-swap`, `nova-burst`.

## Overheat and Critical Vent

Controlled by `loop.json` `overheat` (`enabled: true`):
- Primary shots add `0.065` heat (`heatPerPrimaryShot`). Heat begins decaying after `0.65s` without primary fire at `0.42/s` (modifiable via Bellows Valve Crucible upgrade and Ashen Bellows / Unstable Retort items).
- **Critical Vent:** Firing a Secondary or Special skill while heat is in the sweet spot (`0.80` to `0.99`) consumes heat for a **1.35x** AoE width and range boost plus **0.25s** cooldown refund (and triggers `on-critical-vent` items such as Unstable Retort).
- **Backfire:** Hitting `1.0` heat locks primary fire for `1.2s` and releases a `r=95` knockback pulse (`450` impulse) that shoves and briefly stuns nearby non-boss enemies.

## Elemental Alchemy Reactions

Aimed Secondary and Special skills tagged with an element react with non-frozen `hazard` pools (`src/sim/sim_alchemy.gd`, `obstacles.json` `alchemyReactions`, `4.0s` cooldown per pool):
- **Vitriol Flash** (`fire` / `solar` / `heat` element): detonates the pool for `18 * coefficient` AoE damage + burn DoT (`6 * coefficient` DPS for `3s`) and spawns a `r=75` smoke cloud (`2.0s`) that slows enemy projectiles by `×0.5`. Temporary dynamic pools are consumed on detonation.
- **Shatter Frost** (`cold` / `aether` / `rime` / `void` element): freezes the pool for `reactionCooldown`, deals `12 * coefficient` AoE damage (`r=75`), and stuns/freezes fodder for `1.2s` (elites/bosses `0.6s`).

## Bodies and arena obstacles

Circular arena (`world.json`: `arenaShape: "circle"`, `arenaRadius: 2500`, `arenaRimThickness: 24`). CPU circle/AABB + 128px spatial hash collision. Enemies separate from each other; bosses shove fodder aside; melee chasers hold just outside contact overlap (`radii + 6`) so pack shove does not drag the player.

Obstacles (`Godot/hermetic-rifts/data/catalog/obstacles.json`) use circle-vs-circle push-out in sim. **Bosses collide with pillars** ([0005-bosses-collide-with-pillars](../decisions/0005-bosses-collide-with-pillars.md)).

| Type | Count / Stage | Collision and gameplay rule |
|---|---|---|
| `pillar` (15 typed props across 7 biomes) | 48 | `r=28`. Solid vs player, fodder, elites, and bosses. Blocks player/enemy projectiles and Astral Watcher lasers. Stuns charging Slag Hounds (`0.8s`). |
| `hazard` | 26 (+ up to 8 dynamic) | `r=68`. Bolts fly over. Walking player: `×0.65` speed and `4 * coefficient` DPS. Dashing/i-frames pass cleanly. Fodder/elites: `×0.85` speed. Reacts with elemental skills. |
| `volatile` | 30 | `r=14`. Slight movement block and projectile block. HP `25 * coefficient`, damaged **only** by player skills. At 0 HP: `0.4s` prime telegraph, then `r=110` explosion (`45 * coefficient` to enemies, `18` flat to un-i-framed player; Rime Dock also applies `2.0s` `×0.7` slow). |
| `alchemicalVent` | 12 | `r=55`. `9.0s` cycle (`1.2s` fissure telegraph -> `1.0s` eruption). Deals `10 * coefficient` to enemies / `12` flat + `260` knockback + `1.5s ×0.75` slow to un-i-framed player. |
| `siphonObelisk` | 2-3 | `r=20`, interact `r=64`, `2.0s` channel (`E`). Variants: `obelisk-essence` (spawns 2-5 elites -> Essence reward), `obelisk-reliquary` (20s trial with `-25%` armor -> 3-choice item draft), `obelisk-blood` (spawns 2-4 elites -> 35% heal + reward). |
| `sealedMonolith` | 0 or 1 (`35%` chance/stage) | `r=28` central pillar + `2` destructible seal anchors (`r=14`, `30 HP`). Breaking both anchors spawns periodic rift fodder waves (`9.0s` delay) and the **Rift-Bound Warden** mini-boss; slaying it drops **Homunculus Sting**. |

## Enemy AI archetypes and Elites

9 AI types (`entities.json`, `src/sim/sim_enemies_step.gd`):
- `chase` (Ember Mite, Frost Mite): seeks player (or live Ash Step decoy).
- `ranged` (Ember Spitter, Frost Spitter): maintains standoff `keep..range`, telegraphs, fires team-tagged bolts.
- `sniper` (Astral Watcher): holds at `keep=480`, locks a `1.5s` laser telegraph at windup start, fires hitscan blocked by pillars.
- `cleaver` (Ember Warden, Frost Warden): winds up `0.65s` cone fissures (`120°`, `r=88`) and slams for `18` damage.
- `charger` (Slag Hound): locks between `140..260` px, `0.55s` windup, dashes at `540` px/s; hitting a pillar stuns it for `0.8s`.
- `hexer` (Aether Hexer): keeps `240..340` px standoff and scribes delayed gravity rings (`1.1s` delay, `r=44`, `14` damage, `1.2s ×0.6` slow).
- `spire` (Voltaic Spire): stationary construct summoned by Voltaic Regent / Arch-Alchemist (`chain_anchor`) that projects burning galvanic tethers (`18-20` DPS).
- `rift_warden` (Rift-Bound Warden): Sealed Monolith mini-boss combining `120°` cleaves (`r=90`) and radial `rift_nova` bursts (`r=110` + 6 bolts).
- `boss` (6 Seal Guardians): dedicated duels.

Any non-boss spawn can mutate into an Elite (`1` roll, no stacking affixes) with one of 4 affixes (`loop.json` `eliteAffixes`; [0017-four-elite-affixes](../decisions/0017-four-elite-affixes.md)):
- **Noxious:** Contact slow (`×0.5` for `1.1s`), `0.5s` corpse telegraph, `r=40` pop (`8` dmg), `6.0s` acid pool.
- **Shielder:** Regenerating Aether Shield (`30%` max HP, recharges after `5.0s` unharmed).
- **Burn:** Applies stacking burn DoT (`4.5 * coefficient` DPS for `3.0s`, max 2 stacks) and leaves fire trails (`r=22`, `2.2s` duration every `0.55s`).
- **Chain Lightning:** Every `2.8s` telegraphs a `0.85s` strike (`maxRange: 260`, `strikeRadius: 36`, `12 * coefficient` damage) that can bounce up to `2` times within `150` px. Dodgeable by moving out of the strike circle or using i-frames.

## Boss duels

Director credit spawns halt the moment a Seal Guardian emerges (`BossState.EMERGE_DURATION = 0.85s`). Only boss-owned summons (`summon`, `chain_anchor`) spawn during the duel. Every boss enrages at `50%` HP (`cooldownMul` `0.70-0.75`).

| Chamber | Seal Guardian | Signature kit |
|---|---|---|
| Cinder Yard | **Cinder Heart** | Slag Spray (`fan`), Slag Geyser (`geyser` + pools), Kiln Brood (`ember-mite` ×3) |
| Rime Dock | **Frost Sovereign** | Cryo Lance (`bolt`), Glacial Sweep (`cone`), Rime Prison (`prison` root), Rime Brood (`frost-mite` ×3) |
| Putrid Conservatory / Aether Vault | **Viridian Alchemist** | Vitriol Fan (`fan`), Caustic Eruption (`geyser`), Alembic Rush (`dash_slam`), Fermented Brood (`ember-mite` ×3) |
| Fulmination Foundry | **Voltaic Regent** | Arc Lance (`bolt`), Voltaic Anchors (`chain_anchor` -> `voltaic-spire`), Fulmination Ring (`ring_wave` 12 bolts), Surge Impact (`dash_slam`) |
| Glacial Tomb | **Frost Emperor** | Glacial Spear (`bolt`), Absolute Zero Pulse (`pulse` r=620, sheltered behind pillars), Aether Laser (`laser` + trail pools), Imperial Guard & Brine Retinue (`frost-mite` / `frost-spitter`) |
| Prima Materia Core | **The Arch-Alchemist** | Prima Eruption (`geyser`), Magnum Impact (`dash_slam`), Hermetic Pylons (`chain_anchor`), Azoth Corona (`ring_wave` 14 bolts), Solar Convergence Beam (`laser`), Crucible Host (`ember-mite`) |
