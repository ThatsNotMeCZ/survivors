class_name SimObstacle
extends RefCounted

var id: int = 0
var type: StringName = &"prop"
var x: float = 0.0
var y: float = 0.0
var radius: float = 0.0
var hp: float = 0.0
var max_hp: float = 0.0
var state: StringName = &"detonated"
var timer: float = 0.0
var biome_variant: String = ""
var sub_kind: String = ""
var cycle_timer: float = 0.0
var trial_timer: float = 0.0
var collapse_timer: float = -1.0
var reaction_cooldown: float = 0.0
var progress: float = 0.0
var trial_remaining: int = 0
var erupt_hit_player: bool = false
var erupt_hit_enemies: Array[int] = []
var parent_id: int = 0
var wave_ids: Array[int] = []
var spawn_queue: int = 0
var spawn_timer: float = 0.0
var spawn_seq: int = 0
var discovered: bool = false
var mini_boss_timer: float = 0.0
var mini_boss_spawned: bool = false
var reward_item_id: String = ""


func reset() -> void:
	type = &"prop"
	x = 0.0
	y = 0.0
	radius = 0.0
	hp = 0.0
	max_hp = 0.0
	state = &"detonated"
	timer = 0.0
	biome_variant = ""
	sub_kind = ""
	cycle_timer = 0.0
	trial_timer = 0.0
	collapse_timer = -1.0
	reaction_cooldown = 0.0
	progress = 0.0
	trial_remaining = 0
	erupt_hit_player = false
	erupt_hit_enemies.clear()
	parent_id = 0
	wave_ids.clear()
	spawn_queue = 0
	spawn_timer = 0.0
	spawn_seq = 0
	discovered = false
	mini_boss_timer = 0.0
	mini_boss_spawned = false
	reward_item_id = ""
