extends Node

const VOICE_CAP: int = 12
const WINDOW_MS: int = 1000
const SFX_FULL_RANGE: float = 160.0
const SFX_MAX_RANGE: float = 520.0
const RATE: Dictionary = {
	"hit": 8,
	"crit-hit": 8,
	"death": 6,
	"gem": 10,
	"muzzle": 12,
	"aether-shot": 12,
	"enemy-spit": 8,
}

var _master: float = 0.7
var _sfx: float = 0.8
var _music: float = 0.6
var _muted: bool = false
var _bed: AudioStreamPlayer
var _overlay: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _ui_player: AudioStreamPlayer
var _recent: Dictionary = {}
var _stream_cache: Dictionary = {}
var _bed_dir: String = ""
var _overlay_dir: String = ""
var _bed_last: String = ""
var _overlay_last: String = ""


func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_ensure_bus("UI")
	_bed = AudioStreamPlayer.new()
	_bed.bus = "Music"
	_bed.finished.connect(_on_bed_finished)
	add_child(_bed)
	_overlay = AudioStreamPlayer.new()
	_overlay.bus = "Music"
	_overlay.volume_db = -9.0
	_overlay.finished.connect(_on_overlay_finished)
	add_child(_overlay)
	for _i: int in VOICE_CAP:
		var voice := AudioStreamPlayer.new()
		voice.bus = "SFX"
		add_child(voice)
		_sfx_pool.append(voice)
	_ui_player = AudioStreamPlayer.new()
	_ui_player.bus = "UI"
	add_child(_ui_player)
	get_viewport().gui_focus_changed.connect(func(_c: Control) -> void: play_ui("hover"))
	_apply()


func apply_settings(settings: GameSettings) -> void:
	_master = settings.master_volume
	_sfx = settings.sfx_volume
	_music = settings.music_volume
	_muted = settings.muted
	_apply()


func play_menu() -> void:
	_play_folder(_bed, "res://assets/audio/music/menu")
	_overlay_dir = ""
	_overlay.stop()


func play_stage(stage_id: String) -> void:
	_play_folder(_bed, "res://assets/audio/music/maps/%s" % stage_id)
	_overlay_dir = ""
	_overlay.stop()


func play_boss(boss_id: String) -> void:
	_overlay_dir = ""
	_overlay.stop()
	var target_dir: String = "res://assets/audio/music/boss/%s" % boss_id
	if _play_folder(_bed, target_dir):
		return
	var boss_root: String = "res://assets/audio/music/boss"
	var subdirs: PackedStringArray = DirAccess.get_directories_at(boss_root)
	var fallback_dirs: Array[String] = []
	for d: String in subdirs:
		if d.begins_with("."):
			continue
		var candidate: String = "%s/%s" % [boss_root, d]
		if not _list_ogg_tracks(candidate).is_empty():
			fallback_dirs.append(candidate)
	fallback_dirs.sort()
	if not fallback_dirs.is_empty():
		var idx: int = absi(boss_id.hash()) % fallback_dirs.size()
		_play_folder(_bed, fallback_dirs[idx])


func set_chill(on: bool) -> void:
	if on:
		_bed.volume_db = linear_to_db(maxf(0.001, _music * 0.35 * (0.0 if _muted else _master)))
		_play_folder(_overlay, "res://assets/audio/music/overlay")
	else:
		_overlay_dir = ""
		_overlay.stop()
		_apply()


func play_fx(kind: int, tint: int = 0, distance: float = 0.0) -> void:
	var gain: float = _distance_gain(kind, distance)
	if gain <= 0.01:
		return
	var id: String = _sfx_id(kind, tint)
	if not _allowed(id):
		return
	var stream: AudioStream = _load_sfx(id)
	if stream == null:
		return
	var voice: AudioStreamPlayer = _free_voice()
	if voice == null:
		return
	voice.volume_db = linear_to_db(gain)
	voice.pitch_scale = randf_range(0.94, 1.06)
	voice.stream = stream
	voice.play()


func _distance_gain(kind: int, distance: float) -> float:
	match kind:
		FxIds.BOSS_EMERGE, FxIds.HURT, FxIds.DASH, FxIds.FURNACE_RUSH, FxIds.ASH_STEP, FxIds.AETHER_BLINK, \
		FxIds.IRON_BULWARK, FxIds.CENSURE_BELL, FxIds.SOLAR_BEAM, FxIds.OVERHEAT_BACKFIRE, FxIds.CRITICAL_VENT, \
		FxIds.RITUAL_TIER_1, FxIds.RITUAL_TIER_2, FxIds.RITUAL_RUPTURE, FxIds.TELEPORTER_ACTIVATE, \
		FxIds.MONOLITH_RIFT_OPENED, FxIds.RELIC_UNLOCKED:
			return 1.0
	if distance <= SFX_FULL_RANGE:
		return 1.0
	if distance >= SFX_MAX_RANGE:
		return 0.0
	var t: float = (distance - SFX_FULL_RANGE) / (SFX_MAX_RANGE - SFX_FULL_RANGE)
	return (1.0 - t) * (1.0 - t)


func play_ui(kind: String) -> void:
	if kind == "hover" and _ui_player.playing:
		return
	var path: String = "res://assets/audio/sfx/ui/%s.ogg" % kind
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/sfx/ui/click.ogg"
	if ResourceLoader.exists(path):
		_ui_player.stream = load(path)
		_ui_player.play()


func _sfx_id(kind: int, tint: int) -> String:
	match kind:
		FxIds.HIT:
			return "crit-hit" if tint == 0xFF4422 else "hit"
		FxIds.DEATH:
			return "break" if tint == 0xFF8844 else "death"
		FxIds.MUZZLE:
			return "muzzle"
		FxIds.DASH:
			return "dash"
		FxIds.STRIKE:
			return "strike"
		FxIds.HURT:
			return "hurt"
		FxIds.GEM:
			return "gem"
		FxIds.CENSER_IMPACT:
			return "censer-impact"
		FxIds.CRUCIBLE_IMPACT:
			return "crucible-impact"
		FxIds.TETHER_LATCH:
			return "tether-latch"
		FxIds.RITUAL_TIER_1:
			return "ritual-tier-1"
		FxIds.RITUAL_TIER_2:
			return "ritual-tier-2"
		FxIds.RITUAL_RUPTURE:
			return "ritual-rupture"
		FxIds.OVERHEAT_BACKFIRE:
			return "overheat-backfire"
		FxIds.CRITICAL_VENT:
			return "critical-vent"
		FxIds.VENT_ERUPT:
			return "vent-erupt"
		FxIds.ALCHEMY_FLASH:
			return "alchemy-flash"
		FxIds.ALCHEMY_FROST:
			return "alchemy-frost"
		FxIds.VOLATILE_EXPLODE:
			return "alchemy-frost" if tint == 1 else "crucible-impact"
		FxIds.GEODE_CRACK:
			return "geode-crack"
		FxIds.PARRY_REFLECT:
			return "parry-reflect"
		FxIds.ESSENCE_PICKUP:
			return "essence-pickup"
		FxIds.BOSS_EMERGE:
			return "boss-emerge"
		FxIds.GEYSER_BURST:
			return "geyser-burst"
		FxIds.LIGHTNING_WINDUP:
			return "lightning-windup"
		FxIds.LIGHTNING_STRIKE:
			return "lightning-strike"
		FxIds.MONOLITH_RIFT_OPENED:
			return "monolith-rift"
		FxIds.RELIC_UNLOCKED:
			return "relic-unlocked"
		FxIds.PHOSPHOR_BLAST:
			return "phosphor-blast"
		FxIds.CENSURE_BELL:
			return "censure-bell"
		FxIds.SOLAR_BEAM:
			return "solar-beam"
		FxIds.ASTRAL_COLLAPSE:
			return "astral-collapse"
		FxIds.AETHER_SHOT:
			return "aether-shot"
		FxIds.PRISM_REFRACT:
			return "prism-refract"
		FxIds.FLAIL_SWING:
			return "flail-swing"
		FxIds.BRIMSTONE_HISS:
			return "brimstone-hiss"
		FxIds.IRON_BULWARK:
			return "iron-bulwark"
		FxIds.FURNACE_RUSH:
			return "furnace-rush"
		FxIds.ASH_STEP:
			return "ash-step"
		FxIds.AETHER_BLINK:
			return "aether-blink"
		FxIds.SNIPER_TELEGRAPH:
			return "sniper-telegraph"
		FxIds.ENEMY_SPIT:
			return "enemy-spit"
		FxIds.TELEPORTER_ACTIVATE:
			return "teleporter-activate"
		_:
			return "hit"


func _allowed(id: String) -> bool:
	var cap: int = int(RATE.get(id, 0))
	if cap <= 0:
		return true
	var now: int = Time.get_ticks_msec()
	var prev: Array = _recent.get(id, []) as Array
	var kept: Array[int] = []
	for t_v: Variant in prev:
		var stamp: int = int(t_v)
		if now - stamp < WINDOW_MS:
			kept.append(stamp)
	if kept.size() >= cap:
		_recent[id] = kept
		return false
	kept.append(now)
	_recent[id] = kept
	return true


func _free_voice() -> AudioStreamPlayer:
	for voice: AudioStreamPlayer in _sfx_pool:
		if not voice.playing:
			return voice
	return null


func _load_sfx(id: String) -> AudioStream:
	if _stream_cache.has(id):
		return _stream_cache[id] as AudioStream
	var path: String = "res://assets/audio/sfx/combat/%s.ogg" % id
	if not ResourceLoader.exists(path):
		path = "res://assets/audio/sfx/world/%s.ogg" % id
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = load(path) as AudioStream
	_stream_cache[id] = stream
	return stream


func _list_ogg_tracks(dir: String) -> Array[String]:
	var tracks: Array[String] = []
	if not DirAccess.dir_exists_absolute(dir):
		return tracks
	var files: PackedStringArray = DirAccess.get_files_at(dir)
	for f: String in files:
		if f.ends_with(".ogg"):
			tracks.append("%s/%s" % [dir, f])
	tracks.sort()
	return tracks


func _play_folder(player: AudioStreamPlayer, dir: String) -> bool:
	var tracks: Array[String] = _list_ogg_tracks(dir)
	if tracks.is_empty():
		return false
	var last_track: String = _bed_last if player == _bed else _overlay_last
	var pool: Array[String] = tracks
	if tracks.size() > 1 and last_track != "":
		var filtered: Array[String] = []
		for t: String in tracks:
			if t != last_track:
				filtered.append(t)
		if not filtered.is_empty():
			pool = filtered
	var chosen: String = pool[randi() % pool.size()]
	var stream: AudioStream = load(chosen) as AudioStream
	if stream == null:
		return false
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = tracks.size() == 1
	if player == _bed:
		_bed_dir = dir
		_bed_last = chosen
	else:
		_overlay_dir = dir
		_overlay_last = chosen
	player.stream = stream
	player.play()
	return true


func _on_bed_finished() -> void:
	if _bed_dir != "":
		_play_folder(_bed, _bed_dir)


func _on_overlay_finished() -> void:
	if _overlay_dir != "":
		_play_folder(_overlay, _overlay_dir)


func _apply() -> void:
	var master_idx: int = AudioServer.get_bus_index("Master")
	var music_idx: int = AudioServer.get_bus_index("Music")
	var sfx_idx: int = AudioServer.get_bus_index("SFX")
	var ui_idx: int = AudioServer.get_bus_index("UI")
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, _muted)
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(0.001, _master)))
	if music_idx != -1:
		AudioServer.set_bus_volume_db(music_idx, linear_to_db(maxf(0.001, _music)))
	if sfx_idx != -1:
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(maxf(0.001, _sfx)))
	if ui_idx != -1:
		AudioServer.set_bus_volume_db(ui_idx, 0.0)
	_bed.volume_db = 0.0
	for voice: AudioStreamPlayer in _sfx_pool:
		voice.volume_db = 0.0
	_ui_player.volume_db = 0.0


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
