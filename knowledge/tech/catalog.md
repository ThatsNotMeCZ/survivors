---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Catalog

Canonical numbers live in `Godot/hermetic-rifts/data/catalog/*.json` (loaded by `Godot/hermetic-rifts/src/data/catalog.gd`). Numbers do not belong in sim classes.

Player-facing display strings in Godot come from `Godot/hermetic-rifts/locale/en.csv` via `tr("KEY")` ([design/future.md](../design/future.md), [0010-localization-godot-only](../decisions/0010-localization-godot-only.md)). Keep `name` / `lore` / `title` fields in catalog JSON as structured fallback/reference metadata.

| File | Contains |
|---|---|
| `world.json` | `arenaShape: "circle"`, `arenaRadius: 2500`, `arenaRimThickness: 24`, `width/height: 4000`, `viewZoom: 2.2`, `maxProjectiles: 160`, `defaultSurvivor: "runner"`, `defaultEnemy: "ember-mite"` |
| `loop.json` | `stages` (4 main) + `specialStages` (3), XP curve (`xpBase: 22`, `xpGrowth: 1.22`), caps (`maxFodder: 42`, `maxElites: 8`, `maxSpecialists: 6`, `maxGems: 999`), `director`, `teleporter` (`spawnFromStart: true`, `ritualTiers`, `outsideDecayRate`, `ruptureKnockbackImpulse: 720`), `overheat`, `drops`, `essenceEconomy`, `mercuryGeode`, `eliteAffixes` (4), `difficulty` (`perSecond: 0.002`, `stageBonus: 0.12`, `speedPerCoeff: 0.035`), `rarityWeight`, `loreDropChance`, `portalRadius: 70`, `deathLinger: 2.0` |
| `obstacles.json` | `counts` (`prop: 48`, `hazard: 26`, `volatile: 30`), `dynamicHazards: 8`, `circularPlacement` (`rimPad: 280`, `playerKeepOut: 400`, `teleporterKeepOut: 460`, `minSpacing: 240`), 15 typed `props`, `hazard`, `volatile`, `alchemicalVent` (`count: 12`), `siphonObelisk` (`2-3`), `sealedMonolith` (`0.35` chance), `alchemyReactions`, and `biomes` (7 chambers) |
| `crucible_upgrades.json` | 7 persistent Essence upgrades: `divination-reroll` (140/320/620), `exorcism-banish` (220/520), `fixation-lock` (260/600), `distillation-attunement` (120/240/420/680/1050), `tonic-buffer` (160/360/700), `bellows-valve` (180/400/780), `ascension-seals` (320/620/1040/1600/2500) |
| `survivors.json` | 4 vessels with stats, A/B skill slots (`skills` + `altSkills`), starting items, view, optional `unlock` |
| `skills.json` | 32 skills across 4 vessels (`primary`, `secondary`, `utility`, `special`) |
| `entities.json` | 17 entries (fodder, specialists, constructs, `rift-guardian` mini-boss, 6 bosses), tags, `ai`, contact DPS, rewards, view, `title` + `lore` |
| `items.json` | 26 items (`add` / `pct` / `on-kill` / `on-crit` / `on-hit` / `on-utility` / `on-critical-vent` hooks), rarity, optional `unlock` |
| `stages.json` | Stage definitions mirrored with `loop.json` (`stages` + `specialStages`) |

## Skill slots and implemented effects (`src/sim/sim_skills.gd`)

Slots: `primary` (`hold` or `press`), `secondary` (`press`), `utility` (`press`), `special` (`press`).

16 implemented effect types:
- `projectile` - aimed projectile (optional `pierce`, `flyOver`, `impactRadius`, `split`, etc.)
- `dash` - directional burst + i-frames (optional `decoyDuration` for Ash Step)
- `self-slow` - temporary speed multiplier during cast
- `delayed-strike` - ground telegraph followed by AoE strike at target
- `slow-line` - ground seam applying fodder-only slow + burn/damage
- `tether` - pierces/burns fodder along line and binds/roots first elite or boss hit
- `melee-arc` - sweeping close-quarters arc (`Incense Flail`, `Crucible Cleave`, `Cinder Flail`)
- `harpoon` - piercing tether-pull hook (`Slag Harpoon`)
- `calcinatio-slam` - leap/slam AoE (`Calcinatio Slam`)
- `prism` - refracting prism beam/split (`Prism Lance`, `Prism Refraction`)
- `solar-beam` - channeled directional solar beam (`Solar Convergence`)
- `parry` - timed counter stance (`Quicksilver Parry`)
- `censure-bell` - radial ward/stun pulse (`Censure Bell`)
- `iron-bulwark` - temporary armor/mitigation guard (`Iron Bulwark`)
- `celestial-swap` - spatial swap/blink (`Celestial Swap`)
- `nova-burst` - radial burst (`Mercurial Tempest`, `Penitent Pyre`, `Kiln Overdrive`)

Unknown effect types are errors. Adding a new effect requires adding the case in `src/sim/sim_skills.gd` and documenting it here.

## Survivors (4 vessels, 32 skills)

| id | Display | Title | Unlock |
|---|---|---|---|
| `runner` | Homunculus | The Runner | Default |
| `penitent` | The Penitent | The Caster | `boss-kill` Frost Sovereign in `rime-dock` |
| `flagellant` | The Flagellant | The Crucible Zealot | `boss-kill` Cinder Heart x10 |
| `astromancer` | The Astromancer | The Celestial Seer | `low-hp-boss-kills`: 3 Seal Guardians in one working below 10% HP |

Each vessel carries 4 primary/secondary/utility/special skills (`skills`) and 4 alternate skills (`altSkills`), selectable in The Hall (`4×2` grid).

## Items (26 total: 12 unlocked, 14 locked)

Hook ops (`src/sim/stats.gd`): `add`, `pct`, `on-kill`, `on-crit`, `on-hit`, `on-utility`, `on-critical-vent`. Base crit is `5%` / `×2.0` unless overridden. `philosophers-catalyst` has `secretVaultOnly: true` (granted upon clearing Aether Vault, not in normal level-up drafts).

| id | Display | Rarity | Hook | Unlock |
|---|---|---|---|---|
| `glass-cannon` | Vitriol Veins | rare | +55% damage, -25% max HP | - |
| `goat-hoof` | Cloven Sinew | common | +15% speed | - |
| `brittle-plate` | Slag Carapace | common | +12% armor | - |
| `hair-trigger` | Spasmodic Nerve | uncommon | -15% cooldown | - |
| `overclock` | Bellows Heart | uncommon | +22% AoE radius, +20% projectile speed | `boss-kill`: Slay the Cinder Heart |
| `wax-wings` | Waxen Pinions | common | +35% hazard ward | - |
| `hungry-clip` | Parasitic Alembic | rare | +1.0 HP/s regen, +35% control duration, +25% hurtbox | `elite-kills`: Slay 10 Noxious Elites |
| `lead-core` | Lead Plumbum | common | +25 max HP | - |
| `mercury-vial` | Quicksilver Draught | uncommon | +35% pickup radius, +15% XP gain | - |
| `calcined-lens` | Astrologer's Ocular | rare | +25% crit chance, -0.25s CD on crit, -15% speed | `total-kills`: Slay 300 Dross |
| `salt-ward` | Salt Effigy | common | -12% hurtbox | `stage-clear`: Clear the Cinder Yard |
| `lunar-tithe` | Pale Moon Covenant | lunar | +60% elite/boss damage, +75% crit damage, -25% armor, -25% XP gain | `stage-clear`: Clear the Rime Dock |
| `cinnabar-leech` | Cinnabar Leech | common | +0.3 HP on kill | `total-kills`: Slay 100 Dross |
| `philosophers-catalyst` | Philosopher's Catalyst | rare | +25% damage, +12% crit chance (`stack: "none"`, `secretVaultOnly`) | Aether Vault clear reward |
| `alchemists-loupe` | Alchemist's Loupe | common | +10% crit chance | - |
| `serrated-stylus` | Serrated Stylus | common | `on-hit` vitriolBleed `0.12` | - |
| `quicksilver-caltrops` | Quicksilver Caltrops | common | `on-utility` drop `3` caltrops | - |
| `fulminate-pinch` | Fulminate Pinch | uncommon | +0.40 crit damage | - |
| `ashen-bellows` | Ashen Bellows | common | +25% heat decay multiplier | `run-critical-vents`: 5 Critical Vents in one working |
| `lodestone-seal` | Lodestone Seal | common | +20% circle/obelisk charge rate | `stage1-circle-clear-under-sec`: Stage 1 circle before 3:00 |
| `sanguine-lancet` | Sanguine Lancet | uncommon | `on-crit` heal `3.0` HP | `stage-crits`: 30 Critical Strikes in one chamber |
| `phosphor-gland` | Phosphor Gland | uncommon | `on-kill` corpse blast `1.20` | `volatile-elite-kill`: Slay an Elite with a Volatile |
| `homunculus-sting` | Homunculus Sting | uncommon | `on-hit` `0.10` homing dart proc | `sealed-monolith-pickup`: Break seals of a Sealed Monolith & claim relic |
| `leyden-coil` | Leyden Coil | uncommon | `on-hit` `0.15` chain arc proc | `run-flawless-lightning-elites`: Slay 3 Chain Lightning Elites without being hit by their lightning |
| `unstable-retort` | Unstable Retort | rare | `on-critical-vent` `5` homing shards, +35% heat gain | `boss-kill-with-3-backfires`: Trigger 3 Backfires in one Guardian duel & win |
| `janus-scale` | Janus Scale | lunar | +1.25 crit damage, -40% non-crit damage | `boss-kill-with-lunar`: Slay any Guardian while bearing a Lunar relic |

## Entity AI and Boss kits (`entities.json`)

9 AI types (`src/sim/sim_enemies_step.gd` + `sim_boss.gd`):
- `chase` (`ember-mite`, `frost-mite`)
- `ranged` (`ember-spitter`, `frost-spitter`)
- `sniper` (`enemy-astral-sniper`) - 1.5s locked sightline telegraph, pillar-blocked hitscan
- `cleaver` (`ember-chaser`, `frost-warden`) - 0.65s fissure windup, 120° slam
- `charger` (`slag-hound`) - telegraphed dash; stuns for 0.8s on pillar collision
- `hexer` (`aether-hexer`) - delayed slowing gravity ring (`1.1s` delay, `r=44`)
- `spire` (`voltaic-spire`) - tethered galvanic construct (`speed: 0`)
- `rift_warden` (`rift-guardian`) - Sealed Monolith mini-boss (cleave + radial rift nova + 6 bolts)
- `boss` - dedicated Seal Guardian AI with attack types `bolt`, `fan`, `geyser` (and `meteor`), `cone`, `prison`, `pulse`, `laser`, `dash_slam`, `chain_anchor`, `ring_wave`, `summon`

| Chamber | Boss id | Display | Attacks |
|---|---|---|---|
| `cinder-yard` | `cinder-heart` | Cinder Heart | Slag Spray (`fan`), Slag Geyser (`geyser` + pool), Kiln Brood (`summon` `ember-mite`) |
| `rime-dock` | `frost-sovereign` | Frost Sovereign | Cryo Lance (`bolt`), Glacial Sweep (`cone`), Rime Prison (`prison`), Rime Brood (`summon` `frost-mite`) |
| `putrid-conservatory` / `aether-vault` | `viridian-alchemist` | Viridian Alchemist | Vitriol Fan (`fan`), Caustic Eruption (`geyser`), Alembic Rush (`dash_slam`), Fermented Brood (`summon` `ember-mite`) |
| `fulmination-foundry` | `voltaic-regent` | Voltaic Regent | Arc Lance (`bolt`), Voltaic Anchors (`chain_anchor` -> `voltaic-spire`), Fulmination Ring (`ring_wave`), Surge Impact (`dash_slam`) |
| `glacial-tomb` | `frost-emperor` | Frost Emperor | Glacial Spear (`bolt`), Absolute Zero Pulse (`pulse` r=620), Aether Laser (`laser` + trail pools), Imperial Guard & Brine Retinue (`summon`) |
| `prima-materia-core` | `arch-alchemist` | The Arch-Alchemist | Prima Eruption (`geyser`), Magnum Impact (`dash_slam`), Hermetic Pylons (`chain_anchor`), Azoth Corona (`ring_wave`), Solar Convergence Beam (`laser`), Crucible Host (`summon`) |

## Elite affixes (`loop.json`)

Any non-boss spawn can mutate into an Elite (`1` affix per elite, selected from `loop.eliteAffixes`):
- `noxious` - contact slow (`×0.5` for `1.1s`), `0.5s` corpse delay, pop (`r=40`, `8` dmg), `6.0s` acid pool.
- `shielder` - regenerating Aether Shield (`30%` max HP, recharges after `5.0s` unharmed).
- `burn` - fire DoT (`4.5 * coeff` DPS, `3.0s`, max 2 stacks) + fire trails (`r=22`, `2.2s` duration every `0.55s`).
- `chain_lightning` - every `2.8s` telegraphs `0.85s` arc (`maxRange: 260`, `strikeRadius: 36`, up to `2` bounces within `150`, `12 * coeff` damage).

## Stages (`stages.json` & `loop.json`)

| id | Display | Kicker | Fodder / Ranged / Elite / Boss |
|---|---|---|---|
| `cinder-yard` | Cinder Yard | First Chamber · Nigredo & Calcination | `ember-mite` / `ember-spitter` (0.22) / `ember-chaser` / `cinder-heart` |
| `rime-dock` | Rime Dock | Second Chamber · Albedo & Fixation | `frost-mite` / `frost-spitter` (0.22) / `frost-warden` / `frost-sovereign` |
| `fulmination-foundry` | Fulmination Foundry | Third Chamber · Citrinitas & Conduction | `ember-mite` / `aether-hexer` (0.25) / `slag-hound` / `voltaic-regent` |
| `glacial-tomb` | Glacial Tomb | Fourth Chamber · Rubedo & The Great Seal | `frost-mite` / `frost-spitter` (0.28) / `frost-warden` / `frost-emperor` |
| `putrid-conservatory` | Putrid Conservatory | Alternate Second Chamber · Putrefactio & Fermentation | `ember-mite` / `aether-hexer` (0.25) / `slag-hound` / `viridian-alchemist` |
| `aether-vault` | Aether Vault | Hidden Chamber · Quintessence & Refraction | `frost-mite` / `aether-hexer` (0.30) / `slag-hound` / `viridian-alchemist` |
| `prima-materia-core` | Prima Materia Core | True Crucible · Opus Magnum | `ember-mite` / `aether-hexer` (0.30) / `slag-hound` / `arch-alchemist` |

`enemy-astral-sniper` (Astral Watcher) spawns across all chambers.

## Lore drops and Archives ledger (`src/data/archive_records.gd`)

Kills may drop a treatise scroll (`loreDropChance`: fodder `0.025`, elite `0.25`, boss `0.60`; pool cap `8`, max 1 live per entity id). Collecting unlocks that Bestiary entry's lore; ending or cycling auto-collects remaining orbs.

Chamber unlocks in `ArchiveRecords` record **visited** stages (`stages[0..stage_index]` plus special stages entered) as well as clears (`stageClears`), persisted in `user://records.v1.json`.
