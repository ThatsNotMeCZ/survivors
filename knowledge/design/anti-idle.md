---
type: design
status: active
updated: 2026-12-10
tags: []
---

# Anti-idle bible

VS idle is not "too much power". It is **difficulty-as-quantity**. AOE always beats quantity, so a good combo plays the game.

RoR2 late game is **difficulty-as-quality**: elites, telegraphs, hold the point. Garlic cannot AFK a Malachite.

## Rules (do not ship a feature that breaks these)

1. **Standing still is punished.** Astral Watcher hitscan lasers (1.5s telegraph), Aether Hexer delayed gravity rings, Slag Hound telegraphed charges, Alchemical Vents on a 9s cycle, and all 4 elite affixes: **Shielder** (recharges 30% ward after 5s unharmed), **Noxious** (contact slow + 6s corpse acid pools), **Burn** (stacking fire DoT + moving fire trails), and **Chain Lightning** (0.85s telegraphed arc strikes that punish stationary players). Not extra HP sponges.
2. **At least one player verb every ~2 seconds.** Primary is **player-aimed** (locked A). Auto-fire and auto-aim on primary are banned. Overheat rewards rhythmic firing and timing **Critical Vent** windows (80-99% heat) instead of mindlessly holding fire forever, while punishing over-capping with a 1.2s **Backfire** lock.
3. **Transmutation Circle.** Visible from stage start (`teleporterAt: 0.0`) and activated intentionally with `interact` (`E`). Charging only progresses inside the ring, decays outside (`outsideDecayRate: 0.12`), escalates at ritual tiers (`0.33 / 0.66 / 1.0`), and pulls the horde inward. You cannot AFK outside it.
4. **Quality over quantity.** Live soft caps in `Godot/hermetic-rifts/data/catalog/loop.json`: `42` fodder + `8` elites + `6` specialists + `1` boss (plus boss summons and `1.2x` elite cap multiplier during Hold). Late game is lethal specialists, elites, and boss kits, not 600 passive bodies.
5. **Items have hooks.** Commons and Uncommons are clean grafts or skill-triggered procs (`on-hit`, `on-crit`, `on-kill`, `on-utility`, `on-critical-vent`). Rare and Lunar items cut both ways (for example Vitriol Veins `+55% damage, -25% max HP`, Pale Moon Covenant `+60% elite damage, +75% crit damage, -25% armor, -25% XP`, Janus Scale `+125% crit damage, -40% non-crit damage`). No orbital garlic that solves the run. Locked items stay out of the draft until earned.
6. **Obstacles and arena events are pressure, not cover.** Pillars break edge-kiting and eat bolts, and **bosses collide with pillars** ([0005-bosses-collide-with-pillars](../decisions/0005-bosses-collide-with-pillars.md)). Hazards slow and burn players while rewarding well-timed dashes (i-frames pass cleanly) and elemental **Alchemy Reactions** (`vitriolFlash` and `shatterFrost` triggered by aimed secondary/special skills). Volatiles detonate only after player skill damage and a 0.4s telegraph. Siphon Obelisks and Sealed Monoliths demand active positioning and risk to claim their rewards.

Power fantasy stays: late in a run you **move through** the horde with intention. You do not sit and watch it die.
