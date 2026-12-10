---
type: tech
status: active
updated: 2026-12-10
tags: []
---

# Audio

Audio files live in `Godot/hermetic-rifts/assets/audio/` and are managed by `Godot/hermetic-rifts/src/audio/game_audio.gd` (`GameAudio`).

## Layout (`Godot/hermetic-rifts/assets/audio/`)

| Path | Role |
|---|---|
| `sfx/ui/` | Hall, pause, desk, tablets, recap stings (`click`, `hover`, `reroll`, `lock`, `banish`, etc.) |
| `sfx/combat/` | Skills, hits, dashes, elite / boss (`hit`, `crit-hit`, `aether-shot`, `censer-impact`, etc.) |
| `sfx/world/` | Gems, essence, obstacles, death, portals (`gem`, `death`, `break`, `monolith-rift`, etc.) |
| `music/menu/` | Hall / main menu playlist |
| `music/maps/{stage-id}/` | Chamber playlists (`cinder-yard`, `rime-dock`, `glacial-tomb` present; additional chambers pending) |
| `music/boss/{boss-id}/` | Boss playlists (`cinder-heart`, `frost-sovereign`, `frost-emperor` present; bosses without dedicated folders fall back to an existing boss folder hashed by `boss_id`) |
| `music/overlay/` | Shared chill playlist played during Pause over the ducked stage bed |

## Buses and mix (`src/audio/game_audio.gd`)

`GameAudio` configures 3 buses: `Music`, `SFX`, and `UI`, driven by `GameSettings` (`master_volume`, `sfx_volume`, `music_volume`, `muted`).

| State | Bed (`Music`) | Overlay (`Music`) |
|---|---|---|
| Main Menu / Hall | `music/menu/` | off |
| Active chamber | `music/maps/{stage_id}` | off |
| Boss duel | `music/boss/{boss_id}` (or hashed fallback) | off |
| Pause (`set_chill(true)`) | same map bed, ducked (`_music * 0.35`) | `music/overlay/` (`-9.0` dB) |
| Level-up / Recap | map bed | off |

## SFX pool, spatial falloff, and rate limits

- **Voice cap:** `VOICE_CAP = 12` pooled `AudioStreamPlayer` nodes on the `SFX` bus, with subtle pitch randomization (`0.94..1.06`).
- **Spatial falloff:** `SFX_FULL_RANGE = 160.0` px (`gain = 1.0`) tapering quadratically to `0.0` at `SFX_MAX_RANGE = 520.0` px. Key player/ritual cues (boss emerge, hurt, dashes, parry/bulwark/bell, solar beam, overheat/critical vent, ritual tiers, monolith rift, relic unlock) always play at `1.0`.
- **Rate limits (`WINDOW_MS = 1000`):** `hit: 8`, `crit-hit: 8`, `death: 6`, `gem: 10`, `muzzle: 12`, `aether-shot: 12`, `enemy-spit: 8`.
- **Sim boundary:** `src/sim/` emits `FxIds` events only (`world.fx.emit(...)`) and never touches audio; `arena_view.gd` translates FX events into `GameAudio.play_fx(...)` calls. Death tint `0xFF8844` plays `break` instead of `death`; crit hit tint `0xFF4422` plays `crit-hit`; volatile tint `1` plays `alchemy-frost`.
