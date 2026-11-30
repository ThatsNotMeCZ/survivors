extends Node2D

const GHOST_CAP: int = 10
const SPARK_CAP: int = 24
const IMPACT_CAP: int = 12
const VOL_EXP_CAP: int = 12
const GEYSER_CAP: int = 12
const ARC_CAP: int = 16
const DEATH_GHOST_CAP: int = 48
const CLEAVE_TAIL_DUR: float = 0.45
const DASH_GHOST_CD: float = 0.04
const MOVE_GHOST_CD: float = 0.055
const TRAIL_SPEED: float = 18.0
const GEM_TEXTURE_PATHS: PackedStringArray = [
	"pickups/xp-drop-small.png",
	"pickups/xp-drop-medium.png",
	"pickups/xp-cluster-gold.png",
	"pickups/essence-crystal.png",
]
const GEM_FALLBACK_COLORS: Array[Color] = [
	Color("5ec8d4"),
	Color("5ec8d4"),
	Color("e5c878"),
	Color("e84a5f"),
]
const GEM_FALLBACK_SIZES: PackedInt32Array = [12, 16, 20, 16]

@onready var camera: Camera2D = $Camera2D
@onready var world_root: Node2D = $WorldRoot
@onready var player_sprite: Sprite2D = $WorldRoot/Player

var _fodder_layers: Dictionary = {}
var _fodder_sprites: Array[Sprite2D] = []
var _fodder_attack_played: PackedByteArray = PackedByteArray()
var _elite_sprites: Array[Sprite2D] = []
var _proj_sprites: Array[Sprite2D] = []
var _hazard_sprites: Array[Sprite2D] = []
var _hazard_pool_mats: Array[ShaderMaterial] = []
var _hazard_ring_mats: Array[ShaderMaterial] = []
var _obstacle_sprites: Array[Sprite2D] = []
var _obs_mats: Array[Dictionary] = []
var _volatile_glows: Array[Sprite2D] = []
var _vent_cracks: Array[Sprite2D] = []
var _vent_crack_mats: Array[ShaderMaterial] = []
var _vent_overlays: Array[Sprite2D] = []
var _vent_mats: Array[ShaderMaterial] = []
var _prop_vfx_sprites: Array[Sprite2D] = []
var _cleave_grounds: Array[Sprite2D] = []
var _cleave_ground_mats: Array[ShaderMaterial] = []
var _cleave_overlays: Array[Sprite2D] = []
var _cleave_overlay_mats: Array[ShaderMaterial] = []
var _cleave_tail: PackedFloat32Array = PackedFloat32Array()
var _cleave_last_ang: PackedFloat32Array = PackedFloat32Array()
var _cleave_last_x: PackedFloat32Array = PackedFloat32Array()
var _cleave_last_y: PackedFloat32Array = PackedFloat32Array()
var _geyser_grounds: Array[Sprite2D] = []
var _geyser_ground_mats: Array[ShaderMaterial] = []
var _geyser_overlays: Array[Sprite2D] = []
var _geyser_overlay_mats: Array[ShaderMaterial] = []
var _geyser_life: PackedFloat32Array = PackedFloat32Array()
var _geyser_max: PackedFloat32Array = PackedFloat32Array()
var _dash_tele_line: Sprite2D
var _dash_tele_line_mat: ShaderMaterial
var _dash_tele_ring: Sprite2D
var _dash_tele_ring_mat: ShaderMaterial
var _zone_sprites: Array[Sprite2D] = []
var _zone_mats: Array[Dictionary] = []
var _portal_sprites: Array[Sprite2D] = []
var _portal_mats: Array[ShaderMaterial] = []
var _seal_tether_sprites: Array[Sprite2D] = []
var _seal_tether_mats: Array[ShaderMaterial] = []
var _lore_sprites: Array[Sprite2D] = []
var _lore_glows: Array[Sprite2D] = []
var _ghosts: Array[Sprite2D] = []
var _ghost_life: PackedFloat32Array = PackedFloat32Array()
var _ghost_max: PackedFloat32Array = PackedFloat32Array()
var _ghost_init_a: PackedFloat32Array = PackedFloat32Array()
var _ghost_cd: float = 0.0
var _sparks: Array[Sprite2D] = []
var _spark_life: PackedFloat32Array = PackedFloat32Array()
var _impact_sprites: Array[Sprite2D] = []
var _impact_life: PackedFloat32Array = PackedFloat32Array()
var _impact_max: PackedFloat32Array = PackedFloat32Array()
var _impact_mats: Array[ShaderMaterial] = []
var _vol_exp_sprites: Array[Sprite2D] = []
var _vol_exp_life: PackedFloat32Array = PackedFloat32Array()
var _vol_exp_max: PackedFloat32Array = PackedFloat32Array()
var _vol_exp_mats: Array[ShaderMaterial] = []
var _arc_x0: PackedFloat32Array = PackedFloat32Array()
var _arc_y0: PackedFloat32Array = PackedFloat32Array()
var _arc_x1: PackedFloat32Array = PackedFloat32Array()
var _arc_y1: PackedFloat32Array = PackedFloat32Array()
var _arc_life: PackedFloat32Array = PackedFloat32Array()
var _arc_max: PackedFloat32Array = PackedFloat32Array()
var _arc_colors: Array[Color] = []
var _chain_winding_prev: PackedByteArray = PackedByteArray()
var _lightning_tele_sprites: Array[Sprite2D] = []
var _lightning_tele_mats: Array[ShaderMaterial] = []
var _lightning_bolt_sprites: Array[Sprite2D] = []
var _lightning_bolt_mats: Array[ShaderMaterial] = []
var _lightning_impact_sprites: Array[Sprite2D] = []
var _lightning_impact_life: PackedFloat32Array = PackedFloat32Array()
var _relic_caskets: Array[Sprite2D] = []
var _relic_icons: Array[Sprite2D] = []
var _relic_labels: Array[Label] = []
var _enemy_last_x: PackedFloat32Array = PackedFloat32Array()
var _enemy_last_y: PackedFloat32Array = PackedFloat32Array()
var _enemy_anim: PackedStringArray = PackedStringArray()
var _enemy_anim_t0: PackedFloat32Array = PackedFloat32Array()
var _enemy_windup: PackedFloat32Array = PackedFloat32Array()
var _enemy_prev_alive: PackedByteArray = PackedByteArray()
var _enemy_prev_role: PackedByteArray = PackedByteArray()
var _enemy_prev_def: PackedStringArray = PackedStringArray()
var _enemy_prev_x: PackedFloat32Array = PackedFloat32Array()
var _enemy_prev_y: PackedFloat32Array = PackedFloat32Array()
var _enemy_prev_rad: PackedFloat32Array = PackedFloat32Array()
var _enemy_prev_flip: PackedByteArray = PackedByteArray()
var _enemy_prev_tex: Array[Texture2D] = []
var _enemy_prev_mod: Array[Color] = []
var _prev_sync_run_time: float = -1.0
var _death_sprites: Array[Sprite2D] = []
var _death_mats: Array[ShaderMaterial] = []
var _death_life: PackedFloat32Array = PackedFloat32Array()
var _death_max: PackedFloat32Array = PackedFloat32Array()
var _death_base_pos: PackedVector2Array = PackedVector2Array()
var _death_vel: PackedVector2Array = PackedVector2Array()
var _death_base_scale: PackedVector2Array = PackedVector2Array()
var _death_is_boss: PackedByteArray = PackedByteArray()
var _death_style: PackedFloat32Array = PackedFloat32Array()
var _death_seed: PackedFloat32Array = PackedFloat32Array()
var _death_spark_cd: PackedFloat32Array = PackedFloat32Array()
var _death_cursor: int = 0
var _boss_death_ring: Sprite2D
var _mat_boss_death_ring: ShaderMaterial
var _boss_death_ring_life: float = 0.0
var _boss_death_ring_max: float = 1.1
var _boss_death_ring_style: float = 0.0
var _shake: float = 0.0
var _hurt_flash: float = 0.0
var _hurt_mat: ShaderMaterial
var _mat_tether: ShaderMaterial
var _mat_impact: ShaderMaterial
var _mat_brim: ShaderMaterial
var _mat_cracks: ShaderMaterial
var _mat_ritual_ring: ShaderMaterial
var _mat_circle: ShaderMaterial
var _mat_boss_emerge: ShaderMaterial
var _mat_laser: ShaderMaterial
var _laser: Sprite2D
var _ambient: Sprite2D
var _floor_root: Node2D
var _floor_void: Sprite2D
var _floor_chunks: Array[Sprite2D] = []
var _circle: Sprite2D
var _ritual_ring: Sprite2D
var _circle_cracks: Sprite2D
var _boss_emerge: Sprite2D
var _portal: Sprite2D
var _player_glow: Sprite2D
var _decoy: Sprite2D
var _gem_layers: Array[MultiMeshInstance2D] = []
var _lut_tex: Texture2D
var _prism_tex: Texture2D
var _pickup_spark_tex: Texture2D
var _glow_tex: Texture2D
var _charge_active: float = 0.0
var _cracks_cooled: float = 0.0
var _smooth_ritual_tier: float = 0.0
var _tier_pulse_life: float = 0.0
var _tier_pulse_max: float = 0.50
var _tex_cache: Dictionary = {}
var _last_px: float = 0.0
var _last_py: float = 0.0
var _trail_px: float = 0.0
var _trail_py: float = 0.0
var _trail_inited: bool = false
var _last_stage: int = -1
var _last_stage_gen: int = -1
var _last_boss: bool = false
var _last_overlay: StringName = &""
var _walk_phase: float = 0.0
var _last_facing_left: bool = false
var _last_move_x: float = 0.0
var _last_move_y: float = 0.0


func _ready() -> void:
	if camera == null:
		camera = Camera2D.new()
		add_child(camera)
	camera.make_current()
	_ensure_debug_actions()
	if world_root == null:
		world_root = Node2D.new()
		world_root.name = "WorldRoot"
		add_child(world_root)
	world_root.y_sort_enabled = true
	if player_sprite == null:
		player_sprite = Sprite2D.new()
		player_sprite.name = "Player"
		world_root.add_child(player_sprite)
	var leftover_crosshair: Node = world_root.get_node_or_null("Crosshair")
	if leftover_crosshair != null:
		leftover_crosshair.queue_free()
	_lut_tex = UiAtlas.lut_tex()
	_prism_tex = _make_prism_texture()
	_pickup_spark_tex = _make_pickup_spark_texture()
	_glow_tex = _radial(Color.WHITE, 32)
	_floor_root = Node2D.new()
	_floor_root.z_index = -30
	add_child(_floor_root)
	_floor_void = Sprite2D.new()
	_floor_void.texture = _placeholder(FloorStamp.VOID_COLOR, 16)
	_floor_void.z_index = -1
	_floor_root.add_child(_floor_void)
	_circle_cracks = Sprite2D.new()
	_circle_cracks.z_index = -20
	_circle_cracks.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_circle_cracks.texture = _placeholder(Color.WHITE, 64)
	_mat_cracks = _mat_lut("res://assets/shaders/circle_cracks.gdshader")
	_circle_cracks.material = _mat_cracks
	_circle_cracks.visible = false
	add_child(_circle_cracks)
	_ambient = Sprite2D.new()
	_ambient.centered = false
	_ambient.z_index = 40
	_ambient.texture = _placeholder(Color(1, 1, 1, 1), 64)
	_ambient.material = _mat("res://assets/shaders/ambient_biome.gdshader")
	add_child(_ambient)
	_circle = Sprite2D.new()
	_circle.z_index = -8
	_circle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mat_circle = _mat("res://assets/shaders/cinder_circle.gdshader")
	_circle.material = _mat_circle
	_circle.visible = false
	world_root.add_child(_circle)
	_ritual_ring = Sprite2D.new()
	_ritual_ring.z_index = -7
	_ritual_ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ritual_ring.texture = _placeholder(Color(1, 1, 1, 1), 64)
	_mat_ritual_ring = _mat_lut("res://assets/shaders/teleporter_ring.gdshader")
	_ritual_ring.material = _mat_ritual_ring
	_ritual_ring.visible = false
	world_root.add_child(_ritual_ring)
	_boss_emerge = Sprite2D.new()
	_boss_emerge.z_index = 6
	_boss_emerge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_boss_emerge.texture = _placeholder(Color.WHITE, 64)
	_mat_boss_emerge = _mat_lut("res://assets/shaders/boss_emerge.gdshader")
	_boss_emerge.material = _mat_boss_emerge
	_boss_emerge.visible = false
	world_root.add_child(_boss_emerge)
	_portal = Sprite2D.new()
	_portal.z_index = -7
	_portal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portal.visible = false
	world_root.add_child(_portal)
	_player_glow = Sprite2D.new()
	_player_glow.z_index = 5
	_player_glow.texture = _radial(Color(1.0, 0.87, 0.56, 0.5), 48)
	world_root.add_child(_player_glow)
	_decoy = Sprite2D.new()
	_decoy.z_index = 5
	_decoy.visible = false
	world_root.add_child(_decoy)
	_hurt_mat = _mat("res://assets/shaders/player_hurt.gdshader")
	_mat_tether = _mat("res://assets/shaders/tether.gdshader")
	_mat_impact = _mat_lut("res://assets/shaders/skill_impact.gdshader")
	_mat_brim = _mat_lut("res://assets/shaders/brimstone_line.gdshader")
	_mat_laser = _mat_lut("res://assets/shaders/boss_laser.gdshader")
	_laser = Sprite2D.new()
	_laser.z_index = 6
	_laser.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_laser.texture = _placeholder(Color(1, 1, 1, 1), 64)
	_laser.material = _mat_laser
	_laser.visible = false
	world_root.add_child(_laser)
	_dash_tele_line = Sprite2D.new()
	_dash_tele_line.z_index = 1
	_dash_tele_line.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dash_tele_line.texture = _placeholder(Color.WHITE, 64)
	_dash_tele_line_mat = _mat_lut("res://assets/shaders/boss_laser.gdshader")
	_dash_tele_line.material = _dash_tele_line_mat
	_dash_tele_line.visible = false
	world_root.add_child(_dash_tele_line)
	_dash_tele_ring = Sprite2D.new()
	_dash_tele_ring.z_index = 1
	_dash_tele_ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dash_tele_ring.texture = _placeholder(Color.WHITE, 64)
	_dash_tele_ring_mat = _mat_lut("res://assets/shaders/hazard_pool.gdshader")
	_dash_tele_ring.material = _dash_tele_ring_mat
	_dash_tele_ring.visible = false
	world_root.add_child(_dash_tele_ring)
	player_sprite.material = _hurt_mat
	player_sprite.z_index = 5
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player_sprite.texture = UiAtlas.entity_frame("runner", "idle", 0.0)
	if player_sprite.texture == null:
		player_sprite.texture = _placeholder(Color(0.85, 0.95, 1.0), 32)
	_ghost_life.resize(GHOST_CAP)
	_ghost_max.resize(GHOST_CAP)
	_ghost_init_a.resize(GHOST_CAP)
	_spark_life.resize(SPARK_CAP)
	_impact_life.resize(IMPACT_CAP)
	_impact_max.resize(IMPACT_CAP)
	_vol_exp_life.resize(VOL_EXP_CAP)
	_vol_exp_max.resize(VOL_EXP_CAP)
	_geyser_life.resize(GEYSER_CAP)
	_geyser_max.resize(GEYSER_CAP)
	_arc_x0.resize(ARC_CAP)
	_arc_y0.resize(ARC_CAP)
	_arc_x1.resize(ARC_CAP)
	_arc_y1.resize(ARC_CAP)
	_arc_life.resize(ARC_CAP)
	_arc_max.resize(ARC_CAP)
	for _a: int in ARC_CAP:
		_arc_colors.append(Color("5ad4ff"))
	for _i: int in GHOST_CAP:
		var g := Sprite2D.new()
		g.z_index = 4
		g.visible = false
		g.modulate = Color(1, 1, 1, 0.0)
		g.material = _mat("res://assets/shaders/dash_afterimage.gdshader")
		g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		world_root.add_child(g)
		_ghosts.append(g)
	for _k: int in IMPACT_CAP:
		var impact := Sprite2D.new()
		impact.z_index = 8
		impact.visible = false
		impact.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		impact.texture = _placeholder(Color(1, 1, 1, 1), 64)
		var imat: ShaderMaterial = _mat_lut("res://assets/shaders/skill_impact.gdshader")
		impact.material = imat
		world_root.add_child(impact)
		_impact_sprites.append(impact)
		_impact_mats.append(imat)
	for _v: int in VOL_EXP_CAP:
		var vexp := Sprite2D.new()
		vexp.z_index = 9
		vexp.visible = false
		vexp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		vexp.texture = _placeholder(Color(1, 1, 1, 1), 64)
		var vmat: ShaderMaterial = _mat_lut("res://assets/shaders/volatile_explode.gdshader")
		vexp.material = vmat
		world_root.add_child(vexp)
		_vol_exp_sprites.append(vexp)
		_vol_exp_mats.append(vmat)
	for _g: int in GEYSER_CAP:
		var gg := Sprite2D.new()
		gg.z_index = 1
		gg.visible = false
		gg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gg.texture = _placeholder(Color.WHITE, 64)
		var gg_mat: ShaderMaterial = _mat_lut("res://assets/shaders/boss_geyser.gdshader")
		if gg_mat != null:
			gg_mat.set_shader_parameter("u_layer", 0.0)
		gg.material = gg_mat
		world_root.add_child(gg)
		_geyser_grounds.append(gg)
		_geyser_ground_mats.append(gg_mat)
		var go := Sprite2D.new()
		go.z_index = 6
		go.visible = false
		go.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		go.texture = _placeholder(Color.WHITE, 64)
		var go_mat: ShaderMaterial = _mat_lut("res://assets/shaders/boss_geyser.gdshader")
		if go_mat != null:
			go_mat.set_shader_parameter("u_layer", 1.0)
		go.material = go_mat
		world_root.add_child(go)
		_geyser_overlays.append(go)
		_geyser_overlay_mats.append(go_mat)
	for _j: int in SPARK_CAP:
		var s := Sprite2D.new()
		s.z_index = 12
		s.visible = false
		world_root.add_child(s)
		_sparks.append(s)
	_death_life.resize(DEATH_GHOST_CAP)
	_death_max.resize(DEATH_GHOST_CAP)
	_death_base_pos.resize(DEATH_GHOST_CAP)
	_death_vel.resize(DEATH_GHOST_CAP)
	_death_base_scale.resize(DEATH_GHOST_CAP)
	_death_is_boss.resize(DEATH_GHOST_CAP)
	_death_style.resize(DEATH_GHOST_CAP)
	_death_seed.resize(DEATH_GHOST_CAP)
	_death_spark_cd.resize(DEATH_GHOST_CAP)
	for _d: int in DEATH_GHOST_CAP:
		var dspr := Sprite2D.new()
		dspr.z_index = 4
		dspr.visible = false
		dspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var dmat: ShaderMaterial = _mat_lut("res://assets/shaders/entity_death.gdshader")
		dspr.material = dmat
		world_root.add_child(dspr)
		_death_sprites.append(dspr)
		_death_mats.append(dmat)
	_boss_death_ring = Sprite2D.new()
	_boss_death_ring.z_index = 6
	_boss_death_ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_boss_death_ring.texture = _placeholder(Color.WHITE, 64)
	_mat_boss_death_ring = _mat_lut("res://assets/shaders/boss_emerge.gdshader")
	_boss_death_ring.material = _mat_boss_death_ring
	_boss_death_ring.visible = false
	world_root.add_child(_boss_death_ring)
	_init_gem_layers()


func _init_gem_layers() -> void:
	_gem_layers.clear()
	for k: int in GEM_TEXTURE_PATHS.size():
		var tex: Texture2D = _load_pickup_tex(GEM_TEXTURE_PATHS[k], GEM_FALLBACK_SIZES[k], GEM_FALLBACK_COLORS[k])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_2D
		var gw: float = maxf(float(GEM_FALLBACK_SIZES[k]), float(tex.get_width()))
		var gh: float = maxf(float(GEM_FALLBACK_SIZES[k]), float(tex.get_height()))
		var quad := QuadMesh.new()
		quad.size = Vector2(gw, -gh)
		mm.mesh = quad
		mm.instance_count = 64
		mm.visible_instance_count = 0
		var mmi := MultiMeshInstance2D.new()
		mmi.multimesh = mm
		mmi.z_index = 2
		mmi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mmi.texture = tex
		world_root.add_child(mmi)
		_gem_layers.append(mmi)


func _process(dt: float) -> void:
	var app := get_node_or_null("/root/App")
	if app == null:
		return
	if app.world == null:
		_sync_menu_camera()
		return
	_debug_editor_cheats(app)
	if app.overlay_mode == &"hidden" and app.world.phase == &"levelup":
		app.overlay_mode = &"levelup"
		app.sim_paused = true
	if app.overlay_mode == &"hidden" and (app.world.phase == &"defeat" or app.world.phase == &"victory"):
		app.overlay_mode = &"recap"
		app.sim_paused = true
		if app.world.phase == &"defeat":
			app.records.record_run_end(app.world, "defeat")
		else:
			app.records.record_run_end(app.world, "victory")
	if not app.is_sim_paused():
		var mouse: Vector2 = get_global_mouse_position()
		var frame: InputFrame = DeviceMap.read_frame(0, mouse)
		if app.world.dying or app.world.player.hp <= 0.0:
			_last_move_x = 0.0
			_last_move_y = 0.0
		else:
			_last_move_x = frame.move_x
			_last_move_y = frame.move_y
		var frames: Array[InputFrame] = [frame]
		app.world.step(frames, dt)
		_consume_fx(app)
	_sync_music(app)
	_sync(app.world, dt, bool(app.settings.reduce_vfx), bool(app.settings.screenshake))


func _sync_menu_camera() -> void:
	camera.position = Vector2.ZERO
	camera.offset = Vector2.ZERO
	camera.zoom = Vector2(0.92, 0.92)
	_ambient.visible = false
	if _floor_root != null:
		_floor_root.visible = false
	if _circle_cracks != null:
		_circle_cracks.visible = false
	if world_root != null:
		world_root.visible = false
	queue_redraw()


func _sync(world: SimWorld, dt: float, reduce_vfx: bool, screenshake: bool) -> void:
	if world_root != null:
		world_root.visible = true
	_ambient.visible = not reduce_vfx
	if _floor_root != null:
		_floor_root.visible = true
	var stage: Dictionary = SimLoop.current_stage(world)
	var stage_id: String = String(stage.get("id", ""))
	var biome: String = ArenaBiome.from_stage(stage_id)
	var theme: String = ArenaBiome.theme_from_stage(stage_id)
	if world.stage_gen != _last_stage_gen or world.run_time < _prev_sync_run_time:
		_clear_death_fx()
	_prev_sync_run_time = world.run_time
	if world.stage_gen != _last_stage_gen:
		_last_stage_gen = world.stage_gen
		_apply_stage_art(world, theme)
		_trail_inited = false
		_charge_active = 0.0
		_cracks_cooled = 0.0
		_smooth_ritual_tier = float(world.ritual_tier)
		_tier_pulse_life = 0.0
		_clear_arcs()
	_sync_player(world, dt, biome, reduce_vfx)
	_step_dash_trail(world, dt, biome, reduce_vfx)
	var zoom: float = float(world.catalog.world.get("viewZoom", 2.5))
	camera.zoom = Vector2(zoom, zoom)
	var focus := Vector2(world.player.x, world.player.y)
	if screenshake and _shake > 0.0 and not reduce_vfx:
		focus += Vector2(sin(_shake * 9.0) * _shake, cos(_shake * 11.0) * _shake * 0.7)
	_shake = maxf(0.0, _shake - dt * 18.0)
	camera.offset = Vector2.ZERO
	camera.position = _clamp_arena_camera(world, focus)
	_sync_ambient(world, biome, reduce_vfx)
	_sync_circle(world, stage_id, biome, theme, dt, reduce_vfx)
	_sync_portal(world, reduce_vfx)
	_sync_obstacles(world, biome, theme, reduce_vfx)
	_sync_seal_tethers(world, reduce_vfx)
	_detect_enemy_deaths(world, reduce_vfx, screenshake)
	_sync_fodder(world)
	_sync_elites(world, reduce_vfx)
	_record_enemy_snapshots(world)
	_step_death_fx(dt, world.run_time, reduce_vfx)
	_sync_cleave_fx(world, dt, reduce_vfx)
	_sync_projectiles(world, biome, reduce_vfx)
	_sync_zones(world, reduce_vfx)
	_sync_hazards(world, reduce_vfx)
	_sync_laser(world, reduce_vfx)
	_sync_boss_dash_telegraph(world, reduce_vfx)
	_sync_gems(world)
	_sync_lores(world)
	_sync_relic_pickups(world)
	_sync_lightning_telegraphs(world, reduce_vfx)
	_sync_lightning_bolts(world, reduce_vfx)
	_step_ghosts(dt)
	_step_sparks(dt)
	_step_impacts(dt, world.run_time, reduce_vfx)
	_step_lightning_impacts(dt)
	_step_geysers(dt, world.run_time, reduce_vfx)
	_step_arcs(dt)
	queue_redraw()


func _apply_stage_art(world: SimWorld, theme: String) -> void:
	var circular: bool = world.arena_shape == "circle"
	var r: float = world.arena_radius
	var width: int = maxi(64, int(ceil(r * 2.0))) if circular else int(world.catalog.world.get("width", 6000))
	var height: int = maxi(64, int(ceil(r * 2.0))) if circular else int(world.catalog.world.get("height", 6000))
	var chunks: Array[Dictionary] = FloorStamp.build_chunks(theme, width, height, circular, r)
	if _floor_void != null:
		if circular:
			var span: float = r * 2.0 + 4096.0
			_floor_void.position = Vector2.ZERO
			_floor_void.scale = Vector2(span / 16.0, span / 16.0)
		else:
			var pad_w: float = float(width) + 4096.0
			var pad_h: float = float(height) + 4096.0
			_floor_void.position = Vector2(float(width) * 0.5, float(height) * 0.5)
			_floor_void.scale = Vector2(pad_w / 16.0, pad_h / 16.0)
	while _floor_chunks.size() < chunks.size():
		var cspr := Sprite2D.new()
		cspr.centered = false
		cspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_floor_root.add_child(cspr)
		_floor_chunks.append(cspr)
	for i: int in chunks.size():
		var cdict: Dictionary = chunks[i]
		var rect: Rect2 = cdict.get("rect", Rect2())
		var tex: Texture2D = cdict.get("texture", null)
		var cspr: Sprite2D = _floor_chunks[i]
		cspr.texture = tex
		cspr.position = rect.position
		cspr.scale = Vector2.ONE
		cspr.visible = tex != null
	for i: int in range(chunks.size(), _floor_chunks.size()):
		_floor_chunks[i].visible = false


func _sync_player(world: SimWorld, dt: float, biome: String, reduce_vfx: bool) -> void:
	var sid: String = String(world.survivor.get("id", "runner"))
	var dead: bool = world.player.hp <= 0.0 or world.dying
	var moving: bool = not dead and absf(world.player.x - _last_px) + absf(world.player.y - _last_py) > 0.4
	_last_px = world.player.x
	_last_py = world.player.y
	if moving and world.player.dash_remain <= 0.0:
		_walk_phase += dt * 8.0
	var bob: float = sin(_walk_phase) * 1.5 if moving else 0.0
	if not dead and absf(_last_move_x) >= absf(_last_move_y) and not is_zero_approx(_last_move_x):
		_last_facing_left = _last_move_x < 0.0
	var ptex: Texture2D = UiAtlas.entity_frame(sid, "dead" if dead else ("walk" if moving else "idle"), 0.0 if dead else world.run_time)
	if ptex != null:
		player_sprite.texture = ptex
	player_sprite.position = Vector2(world.player.x, world.player.y + bob)
	player_sprite.flip_h = _last_facing_left
	player_sprite.modulate = Color(1, 1, 1, 0.45 if world.player.iframe_remain > 0.0 else 1.0)
	if _hurt_flash > 0.0:
		_hurt_flash = maxf(0.0, _hurt_flash - dt * 4.0)
	if _hurt_mat != null:
		_hurt_mat.set_shader_parameter("flash", 0.0 if reduce_vfx else _hurt_flash)
	_player_glow.position = player_sprite.position
	_player_glow.modulate = Color(1.0, 0.87, 0.56, 0.48 if biome == "cinder" else 0.32)
	_player_glow.visible = not reduce_vfx
	if world.decoy.active:
		_decoy.visible = true
		_decoy.texture = player_sprite.texture
		_decoy.position = Vector2(world.decoy.x, world.decoy.y)
		_decoy.modulate = Color(0.77, 0.63, 0.35, 0.3 + 0.2 * sin(world.run_time * 8.0))
		_decoy.flip_h = _last_facing_left
	else:
		_decoy.visible = false


func _sync_ambient(world: SimWorld, biome: String, reduce_vfx: bool) -> void:
	var vis: Rect2 = _view_rect()
	var pad: float = 16.0
	var origin: Vector2 = vis.position - Vector2(pad, pad)
	var view_size: Vector2 = vis.size + Vector2(pad * 2.0, pad * 2.0)
	_ambient.centered = false
	_ambient.position = origin
	_ambient.scale = Vector2(view_size.x / 64.0, view_size.y / 64.0)
	_ambient.visible = not reduce_vfx
	if _ambient.material is ShaderMaterial:
		var mat: ShaderMaterial = _ambient.material as ShaderMaterial
		mat.set_shader_parameter("u_time", world.run_time)
		mat.set_shader_parameter("u_biome", 0.0 if biome == "cinder" else 1.0)
		mat.set_shader_parameter("u_view_origin", origin)
		mat.set_shader_parameter("u_view_size", view_size)


func _sync_circle(
	world: SimWorld,
	stage_id: String,
	biome: String,
	theme: String,
	dt: float,
	reduce_vfx: bool,
) -> void:
	var tel_hidden: bool = world.teleporter_state == &"hidden"
	var charging: bool = world.teleporter_state == &"charging"
	var tel_r: float = SimLoop.effective_teleporter_radius(world)
	var in_zone: bool = (
		charging
		and Vector2(world.player.x, world.player.y).distance_to(Vector2(world.teleporter_x, world.teleporter_y))
		<= tel_r
	)
	var pal: Dictionary = _biome_circle_palette(theme)
	var circle_id: String = ArenaBiome.env_id(theme, "circle")
	if not tel_hidden and UiAtlas.env_has(circle_id):
		var circle_img: ImageTexture = UiAtlas.env_image(circle_id)
		_circle.texture = circle_img if circle_img != null else UiAtlas.env_frame(circle_id)
		_circle.visible = true
		_circle.position = Vector2(world.teleporter_x, world.teleporter_y)
		_fit_sprite(_circle, tel_r * 2.0, tel_r * 2.0)
		_circle.material = null if reduce_vfx else _mat_circle
		if not reduce_vfx and _mat_circle != null:
			_mat_circle.set_shader_parameter("u_rune_dim", pal["deep"])
			_mat_circle.set_shader_parameter("u_rune_hot", pal["hot"])
			_mat_circle.set_shader_parameter("u_use_chroma", 1.0)
			_mat_circle.set_shader_parameter("u_rotate_speed", 0.0)
	else:
		_circle.visible = false
	var style: float = _stage_shader_style(stage_id, biome)
	var prog: float = 1.0 if world.teleporter_state == &"done" else clampf(world.teleporter_charge / maxf(world.teleporter_hold, 0.001), 0.0, 1.0)
	var target_tier: float = float(world.ritual_tier)
	if world.ritual_tier == 0:
		_smooth_ritual_tier = 0.0
	else:
		_smooth_ritual_tier = move_toward(_smooth_ritual_tier, target_tier, dt * 1.15)
	_tier_pulse_life = maxf(0.0, _tier_pulse_life - dt)
	var tier_pulse_v: float = clampf(_tier_pulse_life / maxf(_tier_pulse_max, 0.001), 0.0, 1.0)
	_ritual_ring.visible = not tel_hidden
	if _ritual_ring.visible:
		_ritual_ring.position = Vector2(world.teleporter_x, world.teleporter_y)
		var ring_span: float = tel_r * 2.08
		_ritual_ring.scale = Vector2(ring_span / 64.0, ring_span / 64.0)
		var active_v: float = 1.0 if charging else (0.55 if world.teleporter_state == &"ready" else 0.25)
		if reduce_vfx:
			active_v *= 0.6
		if _mat_ritual_ring != null:
			_mat_ritual_ring.set_shader_parameter("u_time", world.run_time)
			_mat_ritual_ring.set_shader_parameter("u_progress", prog)
			_mat_ritual_ring.set_shader_parameter("u_tier", _smooth_ritual_tier)
			_mat_ritual_ring.set_shader_parameter("u_active", active_v)
			_mat_ritual_ring.set_shader_parameter("u_style", style)
			_mat_ritual_ring.set_shader_parameter("u_grid_px", 64.0)
			_mat_ritual_ring.set_shader_parameter("u_tier_pulse", 0.0 if reduce_vfx else tier_pulse_v)
			_mat_ritual_ring.set_shader_parameter("u_use_custom_palette", 1.0)
			_mat_ritual_ring.set_shader_parameter("u_col_dim", pal["deep"])
			_mat_ritual_ring.set_shader_parameter("u_col_mid", pal["mid"])
			_mat_ritual_ring.set_shader_parameter("u_col_hot", pal["core"])
	var boss_summoned: bool = world.teleporter_state == &"done" or world.boss_spawned
	var boss_dead: bool = world.boss_defeated or (world.boss_spawned and world.counts_boss == 0)
	var cracks_on: bool = not reduce_vfx and (charging or boss_summoned)
	if not cracks_on:
		_charge_active = maxf(0.0, _charge_active - dt * 4.0)
	elif boss_summoned:
		_charge_active += (1.0 - _charge_active) * minf(1.0, dt * 5.0)
	else:
		var target: float = 1.0 if in_zone else 0.72
		_charge_active += (target - _charge_active) * minf(1.0, dt * 5.0)
	if boss_dead:
		_cracks_cooled = minf(1.0, _cracks_cooled + dt * 0.75)
	else:
		_cracks_cooled = maxf(0.0, _cracks_cooled - dt * 3.0)
	if _circle_cracks != null:
		var guide_on: bool = not tel_hidden or world.portal_open
		_circle_cracks.visible = not reduce_vfx and (guide_on or _charge_active > 0.01)
		if _circle_cracks.visible:
			var is_circ: bool = world.arena_shape == "circle"
			var span_w: float = world.arena_radius * 2.0 if is_circ else float(world.catalog.world.get("width", 6000.0))
			var span_h: float = world.arena_radius * 2.0 if is_circ else float(world.catalog.world.get("height", 6000.0))
			_circle_cracks.position = Vector2.ZERO if is_circ else Vector2(span_w * 0.5, span_h * 0.5)
			_circle_cracks.scale = Vector2(maxf(1.0, span_w) / 64.0, maxf(1.0, span_h) / 64.0)
			if _mat_cracks != null:
				var cuv_x: float = 0.5 + world.teleporter_x / maxf(span_w, 1.0) if is_circ else world.teleporter_x / maxf(span_w, 1.0)
				var cuv_y: float = 0.5 + world.teleporter_y / maxf(span_h, 1.0) if is_circ else world.teleporter_y / maxf(span_h, 1.0)
				_mat_cracks.set_shader_parameter("u_time", world.run_time)
				_mat_cracks.set_shader_parameter("u_progress", 1.0 if boss_summoned else prog)
				_mat_cracks.set_shader_parameter("u_tier", _smooth_ritual_tier)
				_mat_cracks.set_shader_parameter("u_active", _charge_active)
				_mat_cracks.set_shader_parameter("u_guide_active", 1.0 if guide_on else 0.0)
				_mat_cracks.set_shader_parameter("u_circle_uv", Vector2(cuv_x, cuv_y))
				_mat_cracks.set_shader_parameter("u_circular", 1.0 if is_circ else 0.0)
				_mat_cracks.set_shader_parameter("u_grid_px", clampf(maxf(span_w, span_h) * 0.5, 256.0, 6000.0))
				_mat_cracks.set_shader_parameter("u_span_px", Vector2(maxf(1.0, span_w), maxf(1.0, span_h)))
				_mat_cracks.set_shader_parameter("u_circle_r", tel_r)
				_mat_cracks.set_shader_parameter("u_seed", float(world.stage_gen) * 1.73 + 1.0)
				_mat_cracks.set_shader_parameter("u_boss_active", 1.0 if (boss_summoned and not boss_dead) else 0.0)
				_mat_cracks.set_shader_parameter("u_cooled", _cracks_cooled)
				_mat_cracks.set_shader_parameter("u_col_crust", pal["crust"])
				_mat_cracks.set_shader_parameter("u_col_deep", pal["deep"])
				_mat_cracks.set_shader_parameter("u_col_mid", pal["mid"])
				_mat_cracks.set_shader_parameter("u_col_hot", pal["hot"])
				_mat_cracks.set_shader_parameter("u_col_core", pal["core"])


func _sync_portal(world: SimWorld, _reduce_vfx: bool) -> void:
	_portal.visible = false
	if not world.portal_open or world.portals.is_empty():
		for spr: Sprite2D in _portal_sprites:
			spr.visible = false
		return
	var needed: int = world.portals.size()
	while _portal_sprites.size() < needed:
		var spr := Sprite2D.new()
		spr.z_index = -7
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.texture = _placeholder(Color.WHITE, 64)
		var mat: ShaderMaterial = _mat_lut("res://assets/shaders/portal_vortex.gdshader")
		spr.material = mat
		world_root.add_child(spr)
		_portal_sprites.append(spr)
		_portal_mats.append(mat)
	var hold_need: float = maxf(float(world.catalog.loop.get("portalHold", 1.4)), 0.001)
	var default_r: float = float(world.catalog.loop.get("portalRadius", 70.0))
	for i: int in needed:
		var portal: Dictionary = world.portals[i]
		var spr: Sprite2D = _portal_sprites[i]
		var mat: ShaderMaterial = _portal_mats[i]
		var px: float = float(portal.get("x", 0.0))
		var py: float = float(portal.get("y", 0.0))
		var pr: float = float(portal.get("radius", default_r))
		var hold_pct: float = clampf(float(portal.get("hold", 0.0)) / hold_need, 0.0, 1.0)
		var kind_str: String = String(portal.get("kind", "next"))
		spr.visible = true
		spr.position = Vector2(px, py)
		var span: float = pr * 2.0
		spr.scale = Vector2(span / 64.0, span / 64.0)
		spr.modulate = Color.WHITE
		if mat != null:
			mat.set_shader_parameter("u_kind", _portal_kind_index(kind_str))
			mat.set_shader_parameter("u_hold", hold_pct)
			mat.set_shader_parameter("u_time", world.run_time)
	for i: int in range(needed, _portal_sprites.size()):
		_portal_sprites[i].visible = false


func _portal_kind_index(kind: String) -> float:
	match kind:
		"branch":
			return 1.0
		"secret":
			return 2.0
		"silver":
			return 3.0
		"gold", "demo-seal":
			return 4.0
		"crimson", "true-ending":
			return 5.0
		_:
			return 0.0


func _sync_obstacles(world: SimWorld, biome: String, theme: String, reduce_vfx: bool) -> void:
	while _obstacle_sprites.size() < world.obstacles.cap:
		var spr := Sprite2D.new()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 5
		world_root.add_child(spr)
		_obstacle_sprites.append(spr)
		_obs_mats.append({})
		var glow := Sprite2D.new()
		glow.texture = _glow_tex if _glow_tex != null else _radial(Color.WHITE, 32)
		glow.z_index = 1
		glow.visible = false
		world_root.add_child(glow)
		_volatile_glows.append(glow)
		var vent_crack := Sprite2D.new()
		vent_crack.texture = _placeholder(Color.WHITE, 64)
		vent_crack.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		vent_crack.offset = Vector2(0.0, -12.0)
		vent_crack.scale = Vector2(136.0 / 64.0, 192.0 / 64.0)
		vent_crack.z_index = 0
		vent_crack.visible = false
		var vcmat: ShaderMaterial = _mat_lut("res://assets/shaders/vent_erupt.gdshader")
		if vcmat != null:
			vcmat.set_shader_parameter("u_layer", 0.0)
		vent_crack.material = vcmat
		world_root.add_child(vent_crack)
		_vent_cracks.append(vent_crack)
		_vent_crack_mats.append(vcmat)
		var vent_ov := Sprite2D.new()
		vent_ov.texture = _placeholder(Color.WHITE, 64)
		vent_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		vent_ov.offset = Vector2(0.0, -12.0)
		vent_ov.scale = Vector2(136.0 / 64.0, 192.0 / 64.0)
		vent_ov.z_index = 6
		vent_ov.visible = false
		var vmat: ShaderMaterial = _mat_lut("res://assets/shaders/vent_erupt.gdshader")
		if vmat != null:
			vmat.set_shader_parameter("u_layer", 1.0)
		vent_ov.material = vmat
		world_root.add_child(vent_ov)
		_vent_overlays.append(vent_ov)
		_vent_mats.append(vmat)
		var prop_vfx := Sprite2D.new()
		prop_vfx.texture = _placeholder(Color.WHITE, 64)
		prop_vfx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		prop_vfx.z_index = 6
		prop_vfx.visible = false
		world_root.add_child(prop_vfx)
		_prop_vfx_sprites.append(prop_vfx)
	var hazard_frame: int = 0 if int(floor(world.run_time / 0.45)) % 2 == 0 else 1
	var vent_cfg: Dictionary = DictUtil.d(world.catalog.obstacles, "alchemicalVent")
	var ob_cfg: Dictionary = DictUtil.d(world.catalog.obstacles, "siphonObelisk")
	var burn_cfg: Dictionary = DictUtil.d(world.catalog.loop, "burn")
	for i: int in world.obstacles.cap:
		var spr: Sprite2D = _obstacle_sprites[i]
		var glow: Sprite2D = _volatile_glows[i]
		var vent_crack: Sprite2D = _vent_cracks[i]
		var vent_ov: Sprite2D = _vent_overlays[i]
		var prop_vfx: Sprite2D = _prop_vfx_sprites[i]
		if world.obstacles.alive[i] == 0:
			spr.visible = false
			glow.visible = false
			vent_crack.visible = false
			vent_ov.visible = false
			prop_vfx.visible = false
			continue
		var obs: SimObstacle = world.obstacles.items[i]
		if obs.type != &"vent":
			vent_crack.visible = false
			vent_ov.visible = false
		if obs.type != &"prop":
			prop_vfx.visible = false
		spr.visible = true
		spr.position = Vector2(obs.x, obs.y)
		spr.centered = true
		spr.rotation = 0.0
		spr.modulate = Color.WHITE
		spr.offset = Vector2.ZERO
		spr.scale = Vector2.ONE
		if obs.type == &"vent":
			_sync_vent_obstacle(spr, glow, vent_crack, _vent_crack_mats[i], vent_ov, _vent_mats[i], i, obs, vent_cfg, world.run_time, reduce_vfx)
		elif obs.type == &"obelisk":
			_sync_obelisk_obstacle(spr, glow, i, obs, ob_cfg, world.run_time, reduce_vfx)
		elif obs.type == &"geode":
			_sync_geode_obstacle(spr, glow, obs, world.run_time, reduce_vfx)
		elif obs.type == &"burn_trail":
			_sync_burn_trail_obstacle(spr, glow, i, obs, burn_cfg, world.run_time)
		elif obs.type == &"hazard":
			_sync_hazard_obstacle(spr, glow, i, obs, world, biome, theme, hazard_frame, reduce_vfx)
		elif obs.type == &"volatile":
			_sync_volatile_obstacle(spr, glow, obs, theme, world.run_time, reduce_vfx)
		elif obs.type == &"rift_pillar":
			_sync_rift_pillar_obstacle(spr, glow, obs, world.run_time, reduce_vfx)
		elif obs.type == &"seal_anchor":
			_sync_seal_anchor_obstacle(spr, glow, obs, world.run_time, reduce_vfx)
		else:
			_sync_prop_obstacle(spr, glow, prop_vfx, i, obs, world, theme, reduce_vfx)


func _sync_vent_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	vent_crack: Sprite2D,
	crack_mat: ShaderMaterial,
	vent_ov: Sprite2D,
	ov_mat: ShaderMaterial,
	slot: int,
	obs: SimObstacle,
	vent_cfg: Dictionary,
	run_time: float,
	reduce_vfx: bool,
) -> void:
	spr.remove_meta("env_id")
	spr.texture = UiAtlas.generated_tex("env/env-vent-grate.png", 32, Color("d47a32"))
	spr.scale = Vector2(1.5, 1.5)
	spr.z_index = 1
	glow.visible = false
	var mat: ShaderMaterial = _slot_mat(_obs_mats, slot, "vent", "res://assets/shaders/vent_heat.gdshader", true)
	spr.material = mat
	var st: float = 0.0
	var prog: float = 0.0
	if obs.state == &"telegraph":
		st = 1.0
		var tdur: float = maxf(float(vent_cfg.get("telegraphDuration", 1.2)), 0.001)
		prog = 1.0 - clampf(obs.timer / tdur, 0.0, 1.0)
	elif obs.state == &"erupting":
		st = 2.0
		var adur: float = maxf(float(vent_cfg.get("activeDuration", 1.0)), 0.001)
		prog = 1.0 - clampf(obs.timer / adur, 0.0, 1.0)
	else:
		var cdur: float = maxf(float(vent_cfg.get("cycleInterval", 9.0)), 0.001)
		prog = clampf(obs.cycle_timer / cdur, 0.0, 1.0)
	if mat != null:
		mat.set_shader_parameter("u_state", st)
		mat.set_shader_parameter("u_progress", prog)
		mat.set_shader_parameter("u_time", run_time)
	var vpos := Vector2(obs.x, obs.y)
	var vseed: float = float(obs.id) * 1.37
	var vreduce: float = 1.0 if reduce_vfx else 0.0
	if obs.state == &"telegraph" or obs.state == &"erupting":
		vent_crack.visible = true
		vent_crack.z_index = 0
		vent_crack.position = vpos
		if crack_mat != null:
			crack_mat.set_shader_parameter("u_state", st)
			crack_mat.set_shader_parameter("u_progress", prog)
			crack_mat.set_shader_parameter("u_time", run_time)
			crack_mat.set_shader_parameter("u_seed", vseed)
			crack_mat.set_shader_parameter("u_reduce", vreduce)
			crack_mat.set_shader_parameter("u_layer", 0.0)
	else:
		vent_crack.visible = false
	if obs.state == &"erupting" and not reduce_vfx:
		vent_ov.visible = true
		vent_ov.z_index = 6
		vent_ov.position = vpos
		if ov_mat != null:
			ov_mat.set_shader_parameter("u_state", st)
			ov_mat.set_shader_parameter("u_progress", prog)
			ov_mat.set_shader_parameter("u_time", run_time)
			ov_mat.set_shader_parameter("u_seed", vseed)
			ov_mat.set_shader_parameter("u_reduce", vreduce)
			ov_mat.set_shader_parameter("u_layer", 1.0)
	else:
		vent_ov.visible = false


func _sync_obelisk_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	slot: int,
	obs: SimObstacle,
	ob_cfg: Dictionary,
	run_time: float,
	reduce_vfx: bool,
) -> void:
	spr.remove_meta("env_id")
	var rel: String = "env/obelisk-essence.png"
	var variant: float = 0.0
	var gcol := Color("5ec8d4")
	if obs.sub_kind == "obelisk-reliquary":
		rel = "env/obelisk-reliquary.png"
		variant = 1.0
		gcol = Color("e5c878")
	elif obs.sub_kind == "obelisk-blood":
		rel = "env/obelisk-blood.png"
		variant = 2.0
		gcol = Color("e83b3b")
	spr.texture = UiAtlas.generated_tex(rel, 32, gcol)
	spr.z_index = 5
	_apply_pillar_origin(spr, obs.radius, float(spr.texture.get_height()))
	var st: float = 0.0
	if obs.state == &"channeling":
		st = 1.0
	elif obs.state == &"trial_active":
		st = 2.0
	elif obs.state == &"completed":
		st = 3.0
	var chan_dur: float = maxf(float(ob_cfg.get("channelDuration", 2.0)), 0.001)
	var mat: ShaderMaterial = _slot_mat(_obs_mats, slot, "obelisk", "res://assets/shaders/obelisk_state.gdshader", true)
	spr.material = mat
	if mat != null:
		mat.set_shader_parameter("u_mask_tex", UiAtlas.generated_tex("env/obelisk-mask.png", 32, Color.BLACK))
		mat.set_shader_parameter("u_state", st)
		mat.set_shader_parameter("u_progress", clampf(obs.progress / chan_dur, 0.0, 1.0))
		mat.set_shader_parameter("u_variant", variant)
		mat.set_shader_parameter("u_time", run_time)
	glow.visible = not reduce_vfx and obs.state != &"completed"
	if glow.visible:
		glow.position = Vector2(obs.x, obs.y)
		var a: float = 0.45 if obs.state == &"trial_active" else (0.35 if obs.state == &"channeling" else 0.22)
		glow.modulate = Color(gcol.r, gcol.g, gcol.b, a)
		glow.scale = Vector2(2.0, 2.0) if obs.state == &"trial_active" else Vector2(1.5, 1.5)


func _sync_geode_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	obs: SimObstacle,
	run_time: float,
	reduce_vfx: bool,
) -> void:
	spr.remove_meta("env_id")
	spr.material = null
	var collapse_warn: bool = obs.state == &"intact" and obs.collapse_timer >= 0.0 and obs.collapse_timer < 6.0
	var frame_idx: int = 0
	if obs.state == &"depleted":
		frame_idx = 2
	elif obs.state == &"cracked" or (collapse_warn and int(floor(run_time * 8.0)) % 2 == 0):
		frame_idx = 1
	spr.texture = UiAtlas.generated_frame("env/mercury-geode.png", 32, 32, frame_idx, Color("7ad4ff"))
	spr.z_index = 2 if obs.state == &"depleted" else 5
	_apply_pillar_origin(spr, obs.radius, float(spr.texture.get_height()))
	if collapse_warn and int(floor(run_time * 10.0)) % 2 == 0:
		spr.modulate = Color(1.3, 1.08, 0.68)
	glow.visible = not reduce_vfx and obs.state != &"depleted"
	if glow.visible:
		glow.position = Vector2(obs.x, obs.y)
		glow.modulate = Color(0.55, 0.92, 1.0, 0.45 if obs.state == &"cracked" else 0.28)
		glow.scale = Vector2(1.7, 1.7)


func _sync_burn_trail_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	slot: int,
	obs: SimObstacle,
	burn_cfg: Dictionary,
	run_time: float,
) -> void:
	spr.remove_meta("env_id")
	spr.texture = _placeholder(Color.WHITE, 64)
	var diam: float = maxf(24.0, obs.radius * 2.0)
	spr.scale = Vector2(diam / 64.0, diam / 64.0)
	spr.z_index = 1
	glow.visible = false
	var mat: ShaderMaterial = _slot_mat(_obs_mats, slot, "miasma", "res://assets/shaders/miasma_pool.gdshader", true)
	spr.material = mat
	var dur: float = maxf(float(burn_cfg.get("trailDuration", 2.2)), 0.001)
	if mat != null:
		mat.set_shader_parameter("u_kind", 1.0)
		mat.set_shader_parameter("u_time", run_time)
		mat.set_shader_parameter("u_progress", 1.0 - clampf(obs.timer / dur, 0.0, 1.0))
		mat.set_shader_parameter("u_seed", float(slot + 1) * 5.17)
		mat.set_shader_parameter("u_has_tex", 0.0)
		mat.set_shader_parameter("u_quad_px", Vector2(diam, diam))
		mat.set_shader_parameter("u_reduce", 0.0)


func _sync_hazard_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	slot: int,
	obs: SimObstacle,
	world: SimWorld,
	biome: String,
	theme: String,
	hazard_frame: int,
	reduce_vfx: bool,
) -> void:
	glow.visible = false
	spr.z_index = 1
	var is_frozen: bool = obs.sub_kind == "frozen"
	var timed: bool = obs.timer > 0.0
	if is_frozen or timed:
		var mat: ShaderMaterial = _slot_mat(_obs_mats, slot, "miasma", "res://assets/shaders/miasma_pool.gdshader", true)
		spr.material = mat
		var diam: float = maxf(24.0, obs.radius * 2.0)
		var has_frozen_tex: bool = false
		if is_frozen and not timed:
			var f_env_id: String = ArenaBiome.env_id(theme, "hazard-%d" % hazard_frame)
			if not UiAtlas.env_has(f_env_id):
				f_env_id = ArenaBiome.env_id(theme, "hazard-0")
			has_frozen_tex = UiAtlas.env_has(f_env_id)
			if has_frozen_tex:
				if str(spr.get_meta("env_id", "")) != f_env_id:
					spr.set_meta("env_id", f_env_id)
					var f_img: ImageTexture = UiAtlas.env_image(f_env_id)
					spr.texture = f_img if f_img != null else UiAtlas.env_frame(f_env_id)
				var ftw: float = maxf(1.0, float(spr.texture.get_width())) if spr.texture != null else 64.0
				var fth: float = maxf(1.0, float(spr.texture.get_height())) if spr.texture != null else 64.0
				spr.scale = Vector2(diam / ftw, diam / fth)
			else:
				spr.remove_meta("env_id")
				spr.texture = _placeholder(Color.WHITE, 64)
				spr.scale = Vector2(diam / 64.0, diam / 64.0)
		else:
			spr.remove_meta("env_id")
			spr.texture = _placeholder(Color.WHITE, 64)
			spr.scale = Vector2(diam / 64.0, diam / 64.0)
		var prog: float = 0.0
		if is_frozen:
			prog = 1.0 - clampf(obs.reaction_cooldown / 4.0, 0.0, 1.0)
		elif timed:
			prog = 1.0 - clampf(obs.timer / 6.0, 0.0, 1.0)
		if mat != null:
			mat.set_shader_parameter("u_kind", 2.0 if is_frozen else 0.0)
			mat.set_shader_parameter("u_time", world.run_time)
			mat.set_shader_parameter("u_progress", prog)
			mat.set_shader_parameter("u_seed", float(slot + 1) * 11.13)
			mat.set_shader_parameter("u_has_tex", 1.0 if has_frozen_tex else 0.0)
			mat.set_shader_parameter("u_quad_px", Vector2(diam, diam))
			mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		return
	var env_id: String = ArenaBiome.env_id(theme, "hazard-%d" % hazard_frame)
	if not UiAtlas.env_has(env_id):
		env_id = ArenaBiome.env_id(theme, "hazard-0")
	var has_tex: bool = UiAtlas.env_has(env_id)
	if str(spr.get_meta("env_id", "")) != env_id:
		spr.set_meta("env_id", env_id)
		if has_tex:
			var img: ImageTexture = UiAtlas.env_image(env_id)
			spr.texture = img if img != null else UiAtlas.env_frame(env_id)
		else:
			spr.texture = _placeholder(Color.WHITE, 64)
	var diam_e: float = obs.radius * 2.0
	var tw: float = maxf(1.0, float(spr.texture.get_width())) if spr.texture != null else 64.0
	var th: float = maxf(1.0, float(spr.texture.get_height())) if spr.texture != null else 64.0
	spr.scale = Vector2(diam_e / tw, diam_e / th)
	var hm: ShaderMaterial = _slot_mat(_obs_mats, slot, "env_hazard", "res://assets/shaders/env_hazard.gdshader", false)
	spr.material = hm
	if hm != null:
		var player_in: float = 1.0 if Vector2(world.player.x, world.player.y).distance_to(Vector2(obs.x, obs.y)) <= obs.radius + world.player.radius else 0.0
		var style: float = _hazard_style_for_theme(theme)
		hm.set_shader_parameter("u_time", world.run_time)
		hm.set_shader_parameter("u_style", style)
		hm.set_shader_parameter("u_player_in", player_in)
		hm.set_shader_parameter("u_seed", float(slot + 1) * 13.37)
		hm.set_shader_parameter("u_fade", 1.0)
		hm.set_shader_parameter("u_has_tex", 1.0 if has_tex else 0.0)
		hm.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)


func _sync_volatile_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	obs: SimObstacle,
	theme: String,
	run_time: float,
	reduce_vfx: bool,
) -> void:
	spr.material = null
	var env_id: String = ArenaBiome.env_id(theme, "volatile")
	if str(spr.get_meta("env_id", "")) != env_id:
		spr.set_meta("env_id", env_id)
		spr.texture = UiAtlas.env_frame(env_id) if UiAtlas.env_has(env_id) else _placeholder(Color(0.7, 0.35, 0.15), int(obs.radius * 2.0))
	spr.z_index = 5
	glow.visible = not reduce_vfx
	glow.position = Vector2(obs.x, obs.y)
	var primed: bool = obs.state == &"primed"
	if primed:
		var wobble: float = sin(run_time * 36.0 + float(obs.id))
		spr.scale = Vector2(1.0 + 0.16 * wobble, 1.0 - 0.12 * wobble)
		glow.modulate = Color(1.0, 0.28, 0.08, 0.24 + 0.10 * absf(wobble))
		glow.scale = Vector2(4.2, 4.2)
		if int(floor(run_time * 18.0)) % 2 == 0:
			spr.modulate = Color(1.55, 1.18, 0.72)
	else:
		glow.modulate = Color(1.0, 0.48, 0.10, 0.12)
		glow.scale = Vector2(1.6, 1.6)


func _sync_rift_pillar_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	obs: SimObstacle,
	run_time: float,
	reduce_vfx: bool,
) -> void:
	spr.remove_meta("env_id")
	spr.material = null
	var frame_idx: int = 0
	var gcol := Color("f5d76e")
	if obs.state == &"rift_open":
		frame_idx = 1
		gcol = Color("77ffff")
	elif obs.state == &"cleared":
		frame_idx = 2
	spr.texture = UiAtlas.generated_frame("env/rift-pillar.png", 62, 104, frame_idx, gcol)
	spr.z_index = 5
	_apply_pillar_origin(spr, obs.radius, 104.0)
	glow.visible = not reduce_vfx and obs.state != &"cleared"
	if glow.visible:
		glow.position = Vector2(obs.x, obs.y - 26.0)
		var pulse: float = 0.44 + 0.16 * sin(run_time * 5.0)
		glow.modulate = Color(gcol.r, gcol.g, gcol.b, pulse)
		glow.scale = Vector2(3.0, 3.0) if obs.state == &"rift_open" else Vector2(2.2, 2.2)


func _sync_seal_anchor_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	obs: SimObstacle,
	run_time: float,
	reduce_vfx: bool,
) -> void:
	spr.remove_meta("env_id")
	spr.material = null
	var intact: bool = obs.state == &"intact"
	spr.texture = UiAtlas.generated_frame("env/rift-seal-anchor.png", 16, 16, 0 if intact else 1, Color("77ffff"))
	spr.z_index = 4 if intact else 1
	spr.scale = Vector2(1.5, 1.5)
	glow.visible = not reduce_vfx and intact
	if glow.visible:
		glow.position = Vector2(obs.x, obs.y)
		glow.modulate = Color(0.47, 1.0, 1.0, 0.52 + 0.18 * sin(run_time * 5.5))
		glow.scale = Vector2(1.75, 1.75)


func _sync_seal_tethers(world: SimWorld, reduce_vfx: bool) -> void:
	if world.obstacles == null:
		for tspr: Sprite2D in _seal_tether_sprites:
			tspr.visible = false
		return
	var pairs: Array[Dictionary] = []
	for i: int in world.obstacles.cap:
		if world.obstacles.alive[i] == 0:
			continue
		var anc: SimObstacle = world.obstacles.items[i]
		if anc.type != &"seal_anchor" or anc.state != &"intact":
			continue
		var pillar: SimObstacle = _find_obstacle_by_id(world, anc.parent_id)
		if pillar == null or pillar.state != &"sealed":
			continue
		pairs.append({
			"from": Vector2(anc.x, anc.y - 6.0),
			"to": Vector2(pillar.x, pillar.y - 24.0),
			"seed": float(anc.id) * 2.13,
		})
	while _seal_tether_sprites.size() < pairs.size():
		var spr := Sprite2D.new()
		spr.texture = _placeholder(Color.WHITE, 64)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 4
		spr.visible = false
		var mat: ShaderMaterial = _mat_lut("res://assets/shaders/rift_seal_tether.gdshader")
		spr.material = mat
		world_root.add_child(spr)
		_seal_tether_sprites.append(spr)
		_seal_tether_mats.append(mat)
	for i: int in pairs.size():
		var p0: Vector2 = pairs[i]["from"]
		var p1: Vector2 = pairs[i]["to"]
		var delta: Vector2 = p1 - p0
		var dist: float = maxf(16.0, delta.length())
		var spr: Sprite2D = _seal_tether_sprites[i]
		spr.visible = true
		spr.position = (p0 + p1) * 0.5
		spr.rotation = atan2(delta.y, delta.x)
		spr.scale = Vector2(dist / 64.0, 24.0 / 64.0)
		var mat: ShaderMaterial = _seal_tether_mats[i]
		if mat != null:
			mat.set_shader_parameter("u_time", world.run_time)
			mat.set_shader_parameter("u_seed", float(pairs[i]["seed"]))
			mat.set_shader_parameter("u_color", Vector3(0.467, 1.0, 1.0))
			mat.set_shader_parameter("u_quad_px", Vector2(dist, 24.0))
			mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
	for i: int in range(pairs.size(), _seal_tether_sprites.size()):
		_seal_tether_sprites[i].visible = false


func _sync_prop_obstacle(
	spr: Sprite2D,
	glow: Sprite2D,
	prop_vfx: Sprite2D,
	slot: int,
	obs: SimObstacle,
	world: SimWorld,
	theme: String,
	reduce_vfx: bool,
) -> void:
	var def: Dictionary = SimObstacles.prop_def(world, obs.sub_kind)
	var surface: String = String(def.get("surface", ""))
	if surface != "" and not reduce_vfx:
		var smat: ShaderMaterial = _slot_mat(_obs_mats, slot, "prop_surface", "res://assets/shaders/prop_surface.gdshader", true)
		spr.material = smat
		if smat != null:
			var pal: Dictionary = _biome_circle_palette(theme)
			smat.set_shader_parameter("u_time", world.run_time)
			smat.set_shader_parameter("u_seed", float(obs.id) * 1.37)
			smat.set_shader_parameter("u_mode", 1.0 if surface == "lava_flow" else 0.0)
			smat.set_shader_parameter("u_glow_color", pal["hot"])
			smat.set_shader_parameter("u_reduce", 0.0)
	else:
		spr.material = null
	var env_id: String = String(def.get("sprite", obs.sub_kind))
	if env_id == "" or not UiAtlas.env_has(env_id):
		var fb: String = String(def.get("fallbackSprite", ""))
		if fb != "" and UiAtlas.env_has(fb):
			env_id = fb
		elif theme == "rime" or theme == "glacial" or theme == "aether":
			env_id = "frozen-bollard"
		else:
			env_id = "furnace"
	if str(spr.get_meta("env_id", "")) != env_id:
		spr.set_meta("env_id", env_id)
		spr.texture = UiAtlas.env_frame(env_id) if UiAtlas.env_has(env_id) else _placeholder(Color(0.35, 0.28, 0.22), int(obs.radius * 2.0))
	spr.z_index = 5
	var env_size: Vector2 = UiAtlas.env_rect(env_id).size
	var th: float = maxf(1.0, env_size.y if env_size.y > 0.0 else (float(spr.texture.get_height()) if spr.texture != null else 48.0))
	_apply_pillar_origin(spr, obs.radius, th)
	var near: bool = Vector2(world.player.x, world.player.y).distance_to(Vector2(obs.x, obs.y)) < 170.0
	spr.modulate = Color("ffe8d0") if near else Color.WHITE
	var vfx: Dictionary = DictUtil.d(def, "vfx")
	var vfx_type: String = String(vfx.get("type", ""))
	if vfx_type == "chimney_fire" or vfx_type == "coil_arc":
		var off_y: float = float(vfx.get("offsetY", -86.0))
		var vw: float = float(vfx.get("width", 22.0))
		var vh: float = float(vfx.get("height", 28.0))
		var kind_f: float = 1.0 if vfx_type == "coil_arc" else 0.0
		prop_vfx.visible = true
		prop_vfx.z_index = 6
		prop_vfx.position = Vector2(obs.x, obs.y + off_y)
		prop_vfx.scale = Vector2(vw / 64.0, vh / 64.0)
		var mat: ShaderMaterial = _slot_mat(_obs_mats, slot, "furnace_fire", "res://assets/shaders/furnace_fire.gdshader", true)
		prop_vfx.material = mat
		if mat != null:
			mat.set_shader_parameter("u_time", world.run_time)
			mat.set_shader_parameter("u_seed", float(obs.id) * 1.91)
			mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
			mat.set_shader_parameter("u_vfx_kind", kind_f)
		glow.visible = not reduce_vfx
		if glow.visible:
			glow.position = Vector2(obs.x, obs.y + off_y + 6.0)
			var gcol: Color = _prop_vfx_glow_color(vfx_type)
			var flicker: float = 0.85 + 0.15 * sin(world.run_time * 5.0 + float(obs.id) * 2.3)
			glow.modulate = Color(gcol.r, gcol.g, gcol.b, gcol.a * flicker)
			glow.scale = Vector2(1.25, 1.25)
	else:
		prop_vfx.visible = false
		glow.visible = false


func _sync_fodder(world: SimWorld) -> void:
	while _fodder_sprites.size() < world.enemies.cap:
		var spr := Sprite2D.new()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 2
		world_root.add_child(spr)
		_fodder_sprites.append(spr)
	if _enemy_last_x.size() < world.enemies.cap:
		_enemy_last_x.resize(world.enemies.cap)
		_enemy_last_y.resize(world.enemies.cap)
		_enemy_anim.resize(world.enemies.cap)
		_enemy_anim_t0.resize(world.enemies.cap)
		_enemy_windup.resize(world.enemies.cap)
	if _fodder_attack_played.size() < world.enemies.cap:
		_fodder_attack_played.resize(world.enemies.cap)
	for id: Variant in _fodder_layers.keys():
		(_fodder_layers[id] as MultiMeshInstance2D).multimesh.instance_count = 0
	for i: int in world.enemies.cap:
		var spr: Sprite2D = _fodder_sprites[i]
		if world.enemies.alive[i] == 0 or world.enemies.role[i] != EnemyPool.ROLE_FODDER:
			spr.visible = false
			_fodder_attack_played[i] = 0
			continue
		spr.visible = true
		spr.position = Vector2(world.enemies.x[i], world.enemies.y[i])
		spr.flip_h = world.enemies.facing[i] == 255
		var moved: float = absf(world.enemies.x[i] - _enemy_last_x[i]) + absf(world.enemies.y[i] - _enemy_last_y[i])
		_enemy_last_x[i] = world.enemies.x[i]
		_enemy_last_y[i] = world.enemies.y[i]
		var def_id: String = world.enemies.def_id[i]
		var is_cleaver: bool = def_id == "ember-chaser" or def_id == "frost-warden"
		var attacking: bool = world.enemies.attack_remain[i] > 0.0 or world.enemies.windup[i] > 0.0
		var attack_key: String = world.enemies.anim_name[i] if world.enemies.anim_name[i] != "" else "attack"
		var anim: String = "idle"
		if attacking:
			if is_cleaver:
				anim = attack_key
			else:
				var attack_dur: float = UiAtlas.entity_anim_duration(def_id, attack_key)
				if _fodder_attack_played[i] != 0:
					var elapsed: float = world.run_time - _enemy_anim_t0[i]
					if attack_dur > 0.0 and elapsed < attack_dur:
						anim = attack_key
					else:
						anim = "walk" if moved > 0.35 else "idle"
				else:
					_fodder_attack_played[i] = 1
					_enemy_anim_t0[i] = world.run_time
					anim = attack_key
		else:
			_fodder_attack_played[i] = 0
			anim = "walk" if moved > 0.35 else "idle"
		var clip: String = "%s:%s" % [def_id, anim]
		var wu: float = world.enemies.windup[i]
		if clip != _enemy_anim[i] or wu > _enemy_windup[i] + 0.001:
			var restart_t: bool = wu > _enemy_windup[i] + 0.001
			if clip != _enemy_anim[i] and anim != attack_key:
				restart_t = true
			_enemy_anim[i] = clip
			if restart_t:
				_enemy_anim_t0[i] = world.run_time
		_enemy_windup[i] = wu
		var anim_t: float = world.run_time if anim == "idle" or anim == "walk" else world.run_time - _enemy_anim_t0[i]
		if is_cleaver and attacking and anim == attack_key:
			var half_dur: float = maxf(UiAtlas.entity_anim_duration(def_id, attack_key) * 0.5, 0.125)
			anim_t = 0.0 if wu > 0.0 else half_dur + 0.001
		var tex: Texture2D = UiAtlas.entity_frame(def_id, anim, anim_t)
		if tex != null:
			spr.texture = tex
		elif spr.texture == null:
			spr.texture = _placeholder(Color(0.85, 0.4, 0.25), 24)
		spr.modulate = Color(1.0, 0.85, 0.65) if world.enemies.burn_remain[i] > 0.0 else Color.WHITE


func _sync_elites(world: SimWorld, reduce_vfx: bool) -> void:
	var needed: int = 0
	for i: int in world.enemies.cap:
		if world.enemies.alive[i] != 0 and world.enemies.role[i] != EnemyPool.ROLE_FODDER:
			needed += 1
	while _elite_sprites.size() < needed:
		var spr := Sprite2D.new()
		spr.texture = _placeholder(Color(0.4, 0.7, 1.0), 40)
		spr.material = _mat_lut("res://assets/shaders/elite_outline.gdshader")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 5
		world_root.add_child(spr)
		_elite_sprites.append(spr)
	if _chain_winding_prev.size() < world.enemies.cap:
		_chain_winding_prev.resize(world.enemies.cap)
	var n: int = 0
	var boss_emerging: bool = false
	for i: int in world.enemies.cap:
		if world.enemies.alive[i] == 0:
			_chain_winding_prev[i] = 0
			continue
		var winding_chain: bool = (
			world.enemies.role[i] == EnemyPool.ROLE_ELITE
			and world.enemies.affix[i] == "chain_lightning"
			and world.enemies.chain_cd[i] < 0.0
		)
		_chain_winding_prev[i] = 1 if winding_chain else 0
		if world.enemies.role[i] == EnemyPool.ROLE_FODDER:
			continue
		var spr: Sprite2D = _elite_sprites[n]
		spr.visible = true
		spr.position = Vector2(world.enemies.x[i], world.enemies.y[i])
		spr.flip_h = world.enemies.facing[i] == 255
		spr.scale = Vector2.ONE
		spr.offset = Vector2.ZERO
		if _enemy_last_x.size() < world.enemies.cap:
			_enemy_last_x.resize(world.enemies.cap)
			_enemy_last_y.resize(world.enemies.cap)
			_enemy_anim.resize(world.enemies.cap)
			_enemy_anim_t0.resize(world.enemies.cap)
			_enemy_windup.resize(world.enemies.cap)
		var moved: float = absf(world.enemies.x[i] - _enemy_last_x[i]) + absf(world.enemies.y[i] - _enemy_last_y[i])
		_enemy_last_x[i] = world.enemies.x[i]
		_enemy_last_y[i] = world.enemies.y[i]
		var def_id: String = world.enemies.def_id[i]
		var is_cleaver: bool = def_id == "ember-chaser" or def_id == "frost-warden" or def_id == "rift-guardian"
		var attacking: bool = world.enemies.attack_remain[i] > 0.0 or world.enemies.windup[i] > 0.0
		var anim: String = world.enemies.anim_name[i]
		if is_cleaver and attacking and anim == "":
			anim = "attack"
		if not attacking or anim == "":
			anim = "walk" if moved > 0.35 else "idle"
		var clip: String = "%s:%s" % [def_id, anim]
		var wu: float = world.enemies.windup[i]
		if clip != _enemy_anim[i] or wu > _enemy_windup[i] + 0.001:
			_enemy_anim[i] = clip
			_enemy_anim_t0[i] = world.run_time
		_enemy_windup[i] = wu
		var anim_t: float = world.run_time if anim == "idle" or anim == "walk" else world.run_time - _enemy_anim_t0[i]
		if is_cleaver and attacking and anim == "attack":
			var half_dur: float = maxf(UiAtlas.entity_anim_duration(def_id, "attack") * 0.5, 0.125)
			anim_t = 0.0 if wu > 0.0 else half_dur + 0.001
		var tex: Texture2D = UiAtlas.entity_frame(def_id, anim, anim_t)
		if tex != null:
			spr.texture = tex
		spr.modulate = _entity_modulate(def_id)
		if world.enemies.role[i] == EnemyPool.ROLE_BOSS and world.boss.enemy_index == i and world.boss.emerge_remain > 0.0:
			boss_emerging = true
			var e_prog: float = 1.0 - clampf(world.boss.emerge_remain / BossState.EMERGE_DURATION, 0.0, 1.0)
			if not reduce_vfx:
				spr.offset = Vector2(0.0, lerpf(10.0, 0.0, e_prog))
				spr.scale = Vector2(lerpf(0.72, 1.0, e_prog), lerpf(0.50, 1.0, e_prog))
			if _boss_emerge != null:
				var span_e: float = maxf(world.enemies.radius[i] * 3.4, 96.0)
				_boss_emerge.visible = true
				_boss_emerge.position = Vector2(world.enemies.x[i], world.enemies.y[i])
				_boss_emerge.scale = Vector2(span_e / 64.0, span_e / 64.0)
				if _mat_boss_emerge != null:
					_mat_boss_emerge.set_shader_parameter("u_progress", e_prog)
					_mat_boss_emerge.set_shader_parameter("u_time", world.run_time)
					_mat_boss_emerge.set_shader_parameter("u_style", _boss_emerge_style(def_id))
					_mat_boss_emerge.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		var affix_val: float = 0.0
		var shield_on: float = 0.0
		var corpse: float = 1.0 if world.enemies.corpse_remain[i] > 0.0 else 0.0
		var affix_id: String = world.enemies.affix[i]
		if world.enemies.shielder[i] != 0 or affix_id == "shielder":
			affix_val = 1.0
			shield_on = 1.0 if world.enemies.shield_hp[i] > 0.0 else 0.0
		elif world.enemies.noxious[i] != 0 or affix_id == "noxious":
			affix_val = 2.0
		elif affix_id == "burn":
			affix_val = 3.0
		elif affix_id == "chain_lightning":
			affix_val = 4.0
		if reduce_vfx:
			affix_val = 0.0
		if spr.material is ShaderMaterial:
			var sm: ShaderMaterial = spr.material as ShaderMaterial
			sm.set_shader_parameter("u_affix", affix_val)
			sm.set_shader_parameter("u_shield_active", shield_on)
			sm.set_shader_parameter("u_corpse", corpse)
			sm.set_shader_parameter("u_time", world.run_time)
		n += 1
	for i: int in range(n, _elite_sprites.size()):
		_elite_sprites[i].visible = false
	if not boss_emerging and _boss_emerge != null:
		_boss_emerge.visible = false


func _boss_emerge_style(def_id: String) -> float:
	if def_id == "frost-sovereign" or def_id == "frost-emperor" or def_id.begins_with("frost-"):
		return 1.0
	if def_id == "viridian-alchemist" or def_id.begins_with("putrid-") or def_id.begins_with("acid-") or def_id.begins_with("noxious-"):
		return 2.0
	if def_id == "voltaic-regent" or def_id == "astral-watcher" or def_id.begins_with("aether-"):
		return 3.0
	return 0.0


func _clear_death_fx() -> void:
	for i: int in _enemy_prev_alive.size():
		_enemy_prev_alive[i] = 0
		if i < _enemy_prev_tex.size():
			_enemy_prev_tex[i] = null
	for i: int in DEATH_GHOST_CAP:
		_death_life[i] = 0.0
		if i < _death_sprites.size():
			_death_sprites[i].visible = false
	_boss_death_ring_life = 0.0
	if _boss_death_ring != null:
		_boss_death_ring.visible = false


func _detect_enemy_deaths(world: SimWorld, reduce_vfx: bool, screenshake: bool) -> void:
	var cap: int = world.enemies.cap
	if _enemy_prev_alive.size() < cap:
		_enemy_prev_alive.resize(cap)
		_enemy_prev_role.resize(cap)
		_enemy_prev_def.resize(cap)
		_enemy_prev_x.resize(cap)
		_enemy_prev_y.resize(cap)
		_enemy_prev_rad.resize(cap)
		_enemy_prev_flip.resize(cap)
		while _enemy_prev_tex.size() < cap:
			_enemy_prev_tex.append(null)
			_enemy_prev_mod.append(Color.WHITE)
	for i: int in cap:
		if _enemy_prev_alive[i] != 0 and world.enemies.alive[i] == 0:
			var role_v: int = int(_enemy_prev_role[i])
			var def_id: String = _enemy_prev_def[i]
			var px: float = _enemy_prev_x[i]
			var py: float = _enemy_prev_y[i]
			var rad: float = maxf(12.0, _enemy_prev_rad[i])
			var flip_l: bool = _enemy_prev_flip[i] != 0
			var tex: Texture2D = _enemy_prev_tex[i]
			var mod: Color = _enemy_prev_mod[i]
			var style: float = _boss_emerge_style(def_id)
			var is_boss: bool = role_v == EnemyPool.ROLE_BOSS
			var is_elite: bool = role_v == EnemyPool.ROLE_ELITE
			if tex != null:
				var dur: float = 1.45 if is_boss else (0.58 if is_elite else 0.38)
				var away := Vector2(px - world.player.x, py - world.player.y)
				if away.length_squared() < 1.0:
					away = Vector2.RIGHT
				else:
					away = away.normalized()
				var drift: float = 0.0 if is_boss else (30.0 if is_elite else 45.0)
				_spawn_death_ghost(tex, Vector2(px, py), away * drift, flip_l, mod, dur, style, is_boss, float(i + 1) * 7.31)
			if is_boss:
				if not reduce_vfx and _boss_death_ring != null:
					_boss_death_ring_max = 1.10
					_boss_death_ring_life = 1.10
					_boss_death_ring_style = style
					var span_d: float = maxf(rad * 4.2, 160.0)
					_boss_death_ring.position = Vector2(px, py)
					_boss_death_ring.scale = Vector2(span_d / 64.0, span_d / 64.0)
					_boss_death_ring.visible = true
					if _mat_boss_death_ring != null:
						_mat_boss_death_ring.set_shader_parameter("u_progress", 0.0)
						_mat_boss_death_ring.set_shader_parameter("u_time", world.run_time)
						_mat_boss_death_ring.set_shader_parameter("u_style", style)
						_mat_boss_death_ring.set_shader_parameter("u_reduce", 0.0)
				if not reduce_vfx:
					for k: int in 6:
						var ang: float = (float(k) / 6.0) * TAU
						_spawn_spark(px + cos(ang) * rad * 0.65, py + sin(ang) * rad * 0.65, FxIds.DEATH, 0)
				if screenshake and not reduce_vfx:
					_shake = maxf(_shake, 11.0)
			elif is_elite and not reduce_vfx:
				for k: int in 3:
					var ang: float = (float(k) / 3.0) * TAU + float(i) * 0.7
					_spawn_spark(px + cos(ang) * rad * 0.45, py + sin(ang) * rad * 0.45, FxIds.DEATH, 0)
				if screenshake:
					_shake = maxf(_shake, 3.5)


func _record_enemy_snapshots(world: SimWorld) -> void:
	var cap: int = world.enemies.cap
	if _enemy_prev_alive.size() < cap:
		return
	var elite_slot: int = 0
	for i: int in cap:
		if world.enemies.alive[i] == 0:
			_enemy_prev_alive[i] = 0
			continue
		var role_v: int = world.enemies.role[i]
		_enemy_prev_alive[i] = 1
		_enemy_prev_role[i] = role_v
		_enemy_prev_def[i] = world.enemies.def_id[i]
		_enemy_prev_x[i] = world.enemies.x[i]
		_enemy_prev_y[i] = world.enemies.y[i]
		_enemy_prev_rad[i] = world.enemies.radius[i]
		_enemy_prev_flip[i] = 1 if world.enemies.facing[i] == 255 else 0
		if role_v == EnemyPool.ROLE_FODDER:
			if i < _fodder_sprites.size():
				_enemy_prev_tex[i] = _fodder_sprites[i].texture
				_enemy_prev_mod[i] = _fodder_sprites[i].modulate
		else:
			if elite_slot < _elite_sprites.size():
				_enemy_prev_tex[i] = _elite_sprites[elite_slot].texture
				_enemy_prev_mod[i] = _elite_sprites[elite_slot].modulate
			elite_slot += 1


func _spawn_death_ghost(
	tex: Texture2D,
	pos: Vector2,
	vel: Vector2,
	flip_l: bool,
	mod: Color,
	duration: float,
	style: float,
	is_boss: bool,
	seed_v: float,
) -> void:
	var slot: int = -1
	for i: int in DEATH_GHOST_CAP:
		if _death_life[i] <= 0.0:
			slot = i
			break
	if slot < 0:
		# Recycle an active non-boss slot first so boss death dissolves never get cut short.
		for _step: int in DEATH_GHOST_CAP:
			var cand: int = (_death_cursor + _step) % DEATH_GHOST_CAP
			if _death_is_boss[cand] == 0:
				slot = cand
				_death_cursor = (cand + 1) % DEATH_GHOST_CAP
				break
		if slot < 0:
			slot = _death_cursor
			_death_cursor = (slot + 1) % DEATH_GHOST_CAP
	_death_life[slot] = duration
	_death_max[slot] = duration
	_death_base_pos[slot] = pos
	_death_vel[slot] = vel
	_death_base_scale[slot] = Vector2.ONE
	_death_is_boss[slot] = 1 if is_boss else 0
	_death_style[slot] = style
	_death_seed[slot] = seed_v
	_death_spark_cd[slot] = 0.14 if is_boss else 99.0
	var spr: Sprite2D = _death_sprites[slot]
	spr.texture = tex
	spr.position = pos
	spr.flip_h = flip_l
	spr.modulate = mod
	spr.scale = Vector2.ONE
	spr.z_index = 6 if is_boss else 4
	spr.visible = true


func _step_death_fx(dt: float, run_time: float, reduce_vfx: bool) -> void:
	for i: int in DEATH_GHOST_CAP:
		if _death_life[i] <= 0.0:
			continue
		_death_life[i] = maxf(0.0, _death_life[i] - dt)
		var spr: Sprite2D = _death_sprites[i]
		if _death_life[i] <= 0.0:
			spr.visible = false
			continue
		var dur: float = maxf(_death_max[i], 0.001)
		var prog: float = 1.0 - clampf(_death_life[i] / dur, 0.0, 1.0)
		var elapsed: float = dur - _death_life[i]
		spr.position = _death_base_pos[i] + _death_vel[i] * elapsed * (1.0 - 0.5 * prog)
		var is_boss: bool = _death_is_boss[i] != 0
		if not reduce_vfx:
			if is_boss:
				var pulse_s: float = 1.0 + sin(prog * PI) * 0.08
				spr.scale = Vector2(pulse_s, pulse_s)
				_death_spark_cd[i] -= dt
				if _death_spark_cd[i] <= 0.0 and prog < 0.85:
					_death_spark_cd[i] = 0.14
					var ang: float = run_time * 9.3 + _death_seed[i] + prog * 12.0
					var rad_o: float = 26.0 * (1.0 - prog * 0.5)
					_spawn_spark(spr.position.x + cos(ang) * rad_o, spr.position.y + sin(ang) * rad_o - prog * 18.0, FxIds.DEATH, 0)
			else:
				var pop_s: float = 1.0 + (1.0 - prog) * 0.12 if prog < 0.2 else 1.0
				spr.scale = Vector2(pop_s, pop_s)
		var mat: ShaderMaterial = _death_mats[i]
		if mat != null:
			mat.set_shader_parameter("u_progress", prog)
			mat.set_shader_parameter("u_style", _death_style[i])
			mat.set_shader_parameter("u_is_boss", 1.0 if is_boss else 0.0)
			mat.set_shader_parameter("u_seed", _death_seed[i])
			mat.set_shader_parameter("u_time", run_time)
			mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
	if _boss_death_ring_life > 0.0 and _boss_death_ring != null:
		_boss_death_ring_life = maxf(0.0, _boss_death_ring_life - dt)
		if _boss_death_ring_life <= 0.0 or reduce_vfx:
			_boss_death_ring.visible = false
		else:
			var r_prog: float = 1.0 - clampf(_boss_death_ring_life / maxf(_boss_death_ring_max, 0.001), 0.0, 1.0)
			_boss_death_ring.visible = true
			if _mat_boss_death_ring != null:
				_mat_boss_death_ring.set_shader_parameter("u_progress", r_prog)
				_mat_boss_death_ring.set_shader_parameter("u_time", run_time)
				_mat_boss_death_ring.set_shader_parameter("u_style", _boss_death_ring_style)
				_mat_boss_death_ring.set_shader_parameter("u_reduce", 0.0)


func _sync_cleave_fx(world: SimWorld, dt: float, reduce_vfx: bool) -> void:
	while _cleave_grounds.size() < world.enemies.cap:
		var gspr := Sprite2D.new()
		gspr.texture = _placeholder(Color.WHITE, 64)
		gspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gspr.z_index = 0
		gspr.visible = false
		var gmat: ShaderMaterial = _mat_lut("res://assets/shaders/cleave_slash.gdshader")
		if gmat != null:
			gmat.set_shader_parameter("u_layer", 0.0)
		gspr.material = gmat
		world_root.add_child(gspr)
		_cleave_grounds.append(gspr)
		_cleave_ground_mats.append(gmat)

		var ospr := Sprite2D.new()
		ospr.texture = _placeholder(Color.WHITE, 64)
		ospr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ospr.z_index = 6
		ospr.visible = false
		var omat: ShaderMaterial = _mat_lut("res://assets/shaders/cleave_slash.gdshader")
		if omat != null:
			omat.set_shader_parameter("u_layer", 1.0)
		ospr.material = omat
		world_root.add_child(ospr)
		_cleave_overlays.append(ospr)
		_cleave_overlay_mats.append(omat)
	if _cleave_tail.size() < world.enemies.cap:
		_cleave_tail.resize(world.enemies.cap)
		_cleave_last_ang.resize(world.enemies.cap)
		_cleave_last_x.resize(world.enemies.cap)
		_cleave_last_y.resize(world.enemies.cap)

	var vreduce: float = 1.0 if reduce_vfx else 0.0
	for i: int in world.enemies.cap:
		var gspr: Sprite2D = _cleave_grounds[i]
		var ospr: Sprite2D = _cleave_overlays[i]
		if (
			world.enemies.alive[i] == 0
			or world.enemies.corpse_remain[i] > 0.0
			or world.enemies.ai_state[i] == EnemyPool.AI_STATE_STUN
		):
			_cleave_tail[i] = 0.0
			gspr.visible = false
			ospr.visible = false
			continue
		var def_id: String = world.enemies.def_id[i]
		if def_id == "":
			_cleave_tail[i] = 0.0
			gspr.visible = false
			ospr.visible = false
			continue
		var ai: Dictionary = DictUtil.d(world.catalog.entity(def_id), "ai")
		var ai_t: String = String(ai.get("type", ""))
		if ai_t != "cleaver" and not (ai_t == "rift_warden" and world.enemies.anim_name[i] != "attack-nova"):
			_cleave_tail[i] = 0.0
			gspr.visible = false
			ospr.visible = false
			continue
		var st: float = 0.0
		var prog: float = 0.0
		var epos := Vector2(world.enemies.x[i], world.enemies.y[i])
		var adx: float = world.enemies.aim_x[i] - epos.x
		var ady: float = world.enemies.aim_y[i] - epos.y
		var alen: float = sqrt(adx * adx + ady * ady)
		var base_ang: float = atan2(ady, adx) if alen > 0.001 else (PI if world.enemies.facing[i] == 255 else 0.0)
		if world.enemies.windup[i] > 0.0:
			st = 1.0
			var tdur: float = maxf(float(ai.get("cleaveWindup", ai.get("windup", 0.65))), 0.001)
			prog = 1.0 - clampf(world.enemies.windup[i] / tdur, 0.0, 1.0)
			_cleave_tail[i] = 0.0
			_cleave_last_ang[i] = base_ang
			_cleave_last_x[i] = epos.x
			_cleave_last_y[i] = epos.y
		elif world.enemies.attack_remain[i] > 0.0:
			st = 2.0
			prog = 1.0 - clampf(world.enemies.attack_remain[i] / 0.35, 0.0, 1.0)
			_cleave_tail[i] = CLEAVE_TAIL_DUR
			_cleave_last_ang[i] = base_ang
			_cleave_last_x[i] = epos.x
			_cleave_last_y[i] = epos.y
		elif _cleave_tail[i] > 0.0 and not reduce_vfx:
			_cleave_tail[i] = maxf(0.0, _cleave_tail[i] - dt)
			st = 3.0
			prog = 1.0 - clampf(_cleave_tail[i] / CLEAVE_TAIL_DUR, 0.0, 1.0)
			base_ang = _cleave_last_ang[i]
			epos = Vector2(_cleave_last_x[i], _cleave_last_y[i])
		else:
			gspr.visible = false
			ospr.visible = false
			continue
		var slash_r: float = float(ai.get("cleaveRadius", ai.get("slashRadius", 88.0)))
		var arc_deg: float = float(ai.get("cleaveAngle", ai.get("arcDeg", 120.0)))
		var quad_d: float = slash_r * 2.0
		var sc: float = quad_d / 64.0
		var kind_val: float = 1.0 if String(ai.get("fx", "ember")) == "rime" else 0.0
		var cseed: float = float(i + 1) * 1.73

		gspr.visible = true
		gspr.position = epos
		gspr.rotation = base_ang
		gspr.scale = Vector2(sc, sc)
		var gmat: ShaderMaterial = _cleave_ground_mats[i]
		if gmat != null:
			gmat.set_shader_parameter("u_state", st)
			gmat.set_shader_parameter("u_progress", prog)
			gmat.set_shader_parameter("u_time", world.run_time)
			gmat.set_shader_parameter("u_kind", kind_val)
			gmat.set_shader_parameter("u_arcDeg", arc_deg)
			gmat.set_shader_parameter("u_seed", cseed)
			gmat.set_shader_parameter("u_reduce", vreduce)
			gmat.set_shader_parameter("u_quad_px", Vector2(quad_d, quad_d))
			gmat.set_shader_parameter("u_layer", 0.0)

		if st > 1.5 and st < 2.5 and not reduce_vfx:
			ospr.visible = true
			ospr.position = epos
			ospr.rotation = base_ang
			ospr.scale = Vector2(sc, sc)
			var omat: ShaderMaterial = _cleave_overlay_mats[i]
			if omat != null:
				omat.set_shader_parameter("u_state", st)
				omat.set_shader_parameter("u_progress", prog)
				omat.set_shader_parameter("u_time", world.run_time)
				omat.set_shader_parameter("u_kind", kind_val)
				omat.set_shader_parameter("u_arcDeg", arc_deg)
				omat.set_shader_parameter("u_seed", cseed)
				omat.set_shader_parameter("u_reduce", vreduce)
				omat.set_shader_parameter("u_quad_px", Vector2(quad_d, quad_d))
				omat.set_shader_parameter("u_layer", 1.0)
		else:
			ospr.visible = false


func _entity_modulate(def_id: String) -> Color:
	if UiAtlas.has_own_entity_tex(def_id):
		return Color.WHITE
	if def_id == "arch-alchemist":
		return Color("ffbe55")
	return Color.WHITE


func _emit_chain_lightning_arcs(world: SimWorld, idx: int) -> void:
	var cfg: Dictionary = DictUtil.d(world.catalog.loop, "chainLightning")
	var range_v: float = float(cfg.get("range", 230.0)) + world.player.radius + 20.0
	var ex: float = world.enemies.x[idx]
	var ey: float = world.enemies.y[idx]
	var pdx: float = world.player.x - ex
	var pdy: float = world.player.y - ey
	var pdist: float = sqrt(pdx * pdx + pdy * pdy)
	var bx: float = ex
	var by: float = ey
	if pdist <= range_v:
		_spawn_arc(ex, ey, world.player.x, world.player.y, Color("8ce8ff"), 0.22)
		bx = world.player.x
		by = world.player.y
	var bounce_r: float = float(cfg.get("bounceRange", 160.0))
	var b_max2: float = bounce_r * bounce_r
	var best_idx: int = -1
	var best_d2: float = b_max2
	for o: int in world.obstacles.cap:
		if world.obstacles.alive[o] == 0:
			continue
		var obs: SimObstacle = world.obstacles.items[o]
		if obs.type != &"volatile":
			continue
		var d2: float = (obs.x - bx) * (obs.x - bx) + (obs.y - by) * (obs.y - by)
		if d2 <= best_d2:
			best_d2 = d2
			best_idx = o
	if best_idx >= 0:
		var target_obs: SimObstacle = world.obstacles.items[best_idx]
		_spawn_arc(bx, by, target_obs.x, target_obs.y, Color("ffe870"), 0.22)


func _sync_projectiles(world: SimWorld, biome: String, reduce_vfx: bool) -> void:
	var needed: int = 0
	for i: int in world.projectiles.alive.size():
		if world.projectiles.alive[i] != 0:
			needed += 1
	while _proj_sprites.size() < needed:
		var spr := Sprite2D.new()
		spr.texture = _placeholder(Color(1.0, 0.85, 0.4), 8)
		spr.z_index = 6
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		world_root.add_child(spr)
		_proj_sprites.append(spr)
	var n: int = 0
	for i: int in world.projectiles.alive.size():
		if world.projectiles.alive[i] == 0:
			continue
		var spr: Sprite2D = _proj_sprites[n]
		spr.visible = true
		spr.position = Vector2(world.projectiles.x[i], world.projectiles.y[i])
		spr.rotation = atan2(world.projectiles.vy[i], world.projectiles.vx[i])
		spr.modulate = Color.WHITE
		spr.scale = Vector2.ONE
		var flags: int = int(world.projectiles.flags[i])
		var team: int = int(world.projectiles.team[i])
		var tag: String = world.projectiles.skill_tag[i]
		var elem: String = world.projectiles.element[i]
		if reduce_vfx:
			spr.material = null
			spr.texture = _placeholder(Color(1.0, 0.85, 0.4), 8)
		elif flags & ProjectilePool.FLAG_TETHER != 0:
			spr.material = _mat_tether
			spr.texture = _fx_texture("skill-condemn-tether")
			if _mat_tether != null:
				_mat_tether.set_shader_parameter("u_time", world.run_time)
		elif flags & ProjectilePool.FLAG_IMPACT != 0:
			spr.material = null
			spr.texture = _fx_texture("skill-censer-lob")
		else:
			spr.material = null
			if team == ProjectilePool.TEAM_ENEMY:
				var spit: String = "cinder-spit" if biome == "cinder" else "frost-spit"
				spr.texture = _fx_texture(spit)
				if elem == "burn":
					spr.modulate = Color("ff7a3a")
			elif flags & ProjectilePool.FLAG_PIERCE != 0:
				spr.texture = _fx_texture("skill-aether-pierce")
				if tag == "parry":
					spr.modulate = Color("dff6ff")
				elif tag == "prism_shard":
					spr.modulate = Color("c9adff")
			else:
				spr.texture = _fx_texture("bolt")
				if tag == "harpoon":
					spr.modulate = Color("ffb05c")
					spr.scale = Vector2(1.4, 1.1)
				elif tag == "prism":
					spr.modulate = Color("c9adff")
		if spr.texture == null:
			spr.texture = _placeholder(Color(1.0, 0.85, 0.4), 8)
		n += 1
	for i: int in range(n, _proj_sprites.size()):
		_proj_sprites[i].visible = false


func _sync_zones(world: SimWorld, reduce_vfx: bool) -> void:
	while _zone_sprites.size() < world.zones.cap:
		var spr := Sprite2D.new()
		spr.z_index = 3
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.visible = false
		world_root.add_child(spr)
		_zone_sprites.append(spr)
		_zone_mats.append({})
	for i: int in world.zones.cap:
		var spr: Sprite2D = _zone_sprites[i]
		if world.zones.alive[i] == 0:
			spr.visible = false
			continue
		var k: int = world.zones.kind[i]
		if reduce_vfx and k != ZonePool.ZONE_HEX_SIGIL and k != ZonePool.ZONE_PRISM and k != ZonePool.ZONE_SOLAR_BEAM:
			spr.visible = false
			continue
		spr.visible = true
		spr.modulate = Color.WHITE
		spr.rotation = 0.0
		spr.scale = Vector2.ONE
		spr.z_index = 3
		var progress: float = 1.0 - clampf(world.zones.remain[i] / maxf(world.zones.duration[i], 0.001), 0.0, 1.0)
		if k == ZonePool.ZONE_LINE:
			var bm: ShaderMaterial = _slot_mat(_zone_mats, i, "brim", "res://assets/shaders/brimstone_line.gdshader", true)
			spr.material = bm
			spr.texture = _fx_texture("skill-brimstone-line")
			if spr.texture == null:
				spr.texture = _placeholder(Color(0.9, 0.3, 0.1, 0.8), 16)
			var dx: float = world.zones.dir_x[i]
			var dy: float = world.zones.dir_y[i]
			var length: float = maxf(world.zones.length[i], 24.0)
			var width: float = maxf(world.zones.width[i], 12.0)
			spr.position = Vector2(world.zones.x[i] + dx * length * 0.5, world.zones.y[i] + dy * length * 0.5)
			spr.rotation = atan2(dy, dx)
			spr.scale = Vector2(length / maxf(float(spr.texture.get_width()), 1.0), width / maxf(float(spr.texture.get_height()), 1.0))
			if bm != null:
				bm.set_shader_parameter("u_time", world.run_time)
				bm.set_shader_parameter("u_progress", progress)
				bm.set_shader_parameter("u_seed", float(i) * 0.37)
				bm.set_shader_parameter("u_quad_px", Vector2(length, width))
				bm.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		elif k == ZonePool.ZONE_PRISM:
			spr.material = null
			spr.texture = _prism_tex
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			spr.z_index = 4
			var pulse: float = 0.88 + 0.12 * sin(world.run_time * 6.0)
			var diam_p: float = maxf(world.zones.radius[i] * 1.4, 28.0) * pulse
			spr.scale = Vector2(diam_p / 32.0, diam_p / 32.0)
			spr.rotation = sin(world.run_time * 2.2) * 0.12
			spr.modulate = Color(0.85, 0.72, 1.0, 0.95)
		elif k == ZonePool.ZONE_SOLAR_BEAM:
			var sm_beam: ShaderMaterial = _slot_mat(_zone_mats, i, "solar", "res://assets/shaders/boss_laser.gdshader", true)
			spr.material = sm_beam
			spr.texture = _placeholder(Color.WHITE, 64)
			var dx_b: float = world.zones.dir_x[i]
			var dy_b: float = world.zones.dir_y[i]
			var len_b: float = maxf(world.zones.length[i], 24.0)
			var w_b: float = maxf(world.zones.width[i], 14.0) * 2.4
			spr.position = Vector2(world.zones.x[i] + dx_b * len_b * 0.5, world.zones.y[i] + dy_b * len_b * 0.5)
			spr.rotation = atan2(dy_b, dx_b)
			spr.scale = Vector2(len_b / 64.0, w_b / 64.0)
			spr.modulate = Color.WHITE
			spr.z_index = 6
			if sm_beam != null:
				sm_beam.set_shader_parameter("u_time", world.run_time)
				sm_beam.set_shader_parameter("u_channeling", 1.0)
				sm_beam.set_shader_parameter("u_progress", progress)
				sm_beam.set_shader_parameter("u_style", 5.0)
				sm_beam.set_shader_parameter("u_quad_px", Vector2(len_b, w_b))
				sm_beam.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		elif k == ZonePool.ZONE_CENSURE_BELL or k == ZonePool.ZONE_SWAP_ANCHOR:
			var sm_wave: ShaderMaterial = _slot_mat(_zone_mats, i, "shock", "res://assets/shaders/boss_shockwave.gdshader", true)
			spr.material = sm_wave
			spr.texture = _placeholder(Color.WHITE, 64)
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			var span_w: float = maxf(world.zones.radius[i] * 2.0, 32.0)
			spr.scale = Vector2(span_w / 64.0, span_w / 64.0)
			spr.z_index = 4
			if sm_wave != null:
				sm_wave.set_shader_parameter("u_progress", clampf(progress, 0.05, 1.0))
				sm_wave.set_shader_parameter("u_thickness", 0.18)
				sm_wave.set_shader_parameter("u_style", 3.0 if k == ZonePool.ZONE_CENSURE_BELL else 2.0)
				sm_wave.set_shader_parameter("u_time", world.run_time)
				sm_wave.set_shader_parameter("u_seed", float(i + 1) * 2.71)
				sm_wave.set_shader_parameter("u_quad_px", Vector2(span_w, span_w))
				sm_wave.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		elif k == ZonePool.ZONE_SMOKE_CLOUD:
			var sm_smoke: ShaderMaterial = _slot_mat(_zone_mats, i, "miasma", "res://assets/shaders/miasma_pool.gdshader", true)
			spr.material = sm_smoke
			spr.texture = _placeholder(Color.WHITE, 64)
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			var span_s: float = maxf(world.zones.radius[i] * 2.0, 32.0)
			spr.scale = Vector2(span_s / 64.0, span_s / 64.0)
			spr.z_index = 4
			spr.modulate = Color.WHITE
			if sm_smoke != null:
				sm_smoke.set_shader_parameter("u_kind", 3.0)
				sm_smoke.set_shader_parameter("u_time", world.run_time)
				sm_smoke.set_shader_parameter("u_progress", progress)
				sm_smoke.set_shader_parameter("u_seed", float(i + 1) * 4.7)
				sm_smoke.set_shader_parameter("u_has_tex", 0.0)
				sm_smoke.set_shader_parameter("u_quad_px", Vector2(span_s, span_s))
				sm_smoke.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		elif k == ZonePool.ZONE_FROZEN_PATCH:
			var sm_ice: ShaderMaterial = _slot_mat(_zone_mats, i, "miasma", "res://assets/shaders/miasma_pool.gdshader", true)
			spr.material = sm_ice
			spr.texture = _placeholder(Color.WHITE, 64)
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			var span_f: float = maxf(world.zones.radius[i] * 2.35, 40.0)
			spr.scale = Vector2(span_f / 64.0, span_f / 64.0)
			spr.z_index = 0
			spr.modulate = Color.WHITE
			if sm_ice != null:
				sm_ice.set_shader_parameter("u_kind", 4.0)
				sm_ice.set_shader_parameter("u_time", world.run_time)
				sm_ice.set_shader_parameter("u_progress", progress)
				sm_ice.set_shader_parameter("u_seed", float(i + 1) * 3.1)
				sm_ice.set_shader_parameter("u_has_tex", 0.0)
				sm_ice.set_shader_parameter("u_quad_px", Vector2(span_f, span_f))
				sm_ice.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		elif k == ZonePool.ZONE_HEX_SIGIL:
			var sm_hex: ShaderMaterial = _slot_mat(_zone_mats, i, "shock", "res://assets/shaders/boss_shockwave.gdshader", true)
			spr.material = sm_hex
			spr.texture = _placeholder(Color.WHITE, 64)
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			var span_x: float = maxf(world.zones.radius[i] * 2.0, 32.0)
			spr.scale = Vector2(span_x / 64.0, span_x / 64.0)
			spr.z_index = 2
			spr.modulate = Color.WHITE
			if sm_hex != null:
				sm_hex.set_shader_parameter("u_progress", clampf(0.18 + progress * 0.78, 0.0, 0.96))
				sm_hex.set_shader_parameter("u_thickness", 0.14)
				sm_hex.set_shader_parameter("u_style", 4.0)
				sm_hex.set_shader_parameter("u_time", world.run_time)
				sm_hex.set_shader_parameter("u_seed", float(i + 1) * 3.83)
				sm_hex.set_shader_parameter("u_quad_px", Vector2(span_x, span_x))
				sm_hex.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		elif k == ZonePool.ZONE_CALTROP:
			spr.material = null
			spr.texture = UiAtlas.item_tex("quicksilver-caltrops")
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			spr.scale = Vector2(0.75, 0.75)
			spr.z_index = 2
			spr.modulate = Color(1.0, 1.0, 1.0, 0.92 if world.zones.remain[i] > 0.6 else 0.5)
		elif k == ZonePool.ZONE_PHOSPHOR_BLAST:
			# Crisp pixelated priming reticle on the corpse (single detonation plays on FxIds.PHOSPHOR_BLAST).
			var pm: ShaderMaterial = _slot_mat(_zone_mats, i, "impact", "res://assets/shaders/skill_impact.gdshader", true)
			spr.material = pm
			spr.texture = _placeholder(Color.WHITE, 64)
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			var p_span: float = 36.0
			spr.scale = Vector2(p_span / 64.0, p_span / 64.0)
			spr.z_index = 3
			spr.modulate = Color.WHITE
			if pm != null:
				pm.set_shader_parameter("u_time", world.run_time)
				pm.set_shader_parameter("u_progress", progress)
				pm.set_shader_parameter("u_kind", 6.0)
				pm.set_shader_parameter("u_style", 0.0)
				pm.set_shader_parameter("u_is_crit", 0.0)
				pm.set_shader_parameter("u_seed", float(i + 1) * 3.71)
				pm.set_shader_parameter("u_quad_px", Vector2(p_span, p_span))
				pm.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
		else:
			var im: ShaderMaterial = _slot_mat(_zone_mats, i, "impact", "res://assets/shaders/skill_impact.gdshader", true)
			spr.material = im
			spr.texture = _placeholder(Color.WHITE, 64)
			spr.position = Vector2(world.zones.x[i], world.zones.y[i])
			var rad: float = maxf(world.zones.radius[i] * 2.0, 24.0)
			spr.scale = Vector2(rad / 64.0, rad / 64.0)
			if im != null:
				im.set_shader_parameter("u_time", world.run_time)
				im.set_shader_parameter("u_progress", progress)
				im.set_shader_parameter("u_kind", 6.0)
				im.set_shader_parameter("u_style", 0.0)
				im.set_shader_parameter("u_is_crit", 0.0)
				im.set_shader_parameter("u_seed", float(i + 1) * 5.13)
				im.set_shader_parameter("u_quad_px", Vector2(rad, rad))
				im.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)


func _sync_hazards(world: SimWorld, reduce_vfx: bool) -> void:
	var needed: int = 0
	for i: int in world.boss_hazards.cap:
		if world.boss_hazards.alive[i] != 0:
			needed += 1
	while _hazard_sprites.size() < needed:
		var spr := Sprite2D.new()
		spr.texture = _placeholder(Color(1, 1, 1, 1), 64)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var pmat: ShaderMaterial = _mat_lut("res://assets/shaders/hazard_pool.gdshader")
		var rmat: ShaderMaterial = _mat_lut("res://assets/shaders/boss_shockwave.gdshader")
		spr.material = pmat
		spr.z_index = 1
		world_root.add_child(spr)
		_hazard_sprites.append(spr)
		_hazard_pool_mats.append(pmat)
		_hazard_ring_mats.append(rmat)
	var n: int = 0
	var vreduce: float = 1.0 if reduce_vfx else 0.0
	for i: int in world.boss_hazards.cap:
		if world.boss_hazards.alive[i] == 0:
			continue
		var spr: Sprite2D = _hazard_sprites[n]
		var hkind: int = int(world.boss_hazards.kind[i])
		spr.visible = not reduce_vfx or hkind == BossHazardPool.HAZ_RING or hkind == BossHazardPool.HAZ_METEOR or hkind == BossHazardPool.HAZ_PRISON or hkind == BossHazardPool.HAZ_CONE or hkind == BossHazardPool.HAZ_PULSE
		spr.position = Vector2(world.boss_hazards.x[i], world.boss_hazards.y[i])
		if hkind == BossHazardPool.HAZ_RING:
			var max_r: float = maxf(world.boss_hazards.pool_radius[i], 1.0)
			var cur_r: float = clampf(world.boss_hazards.radius[i], 0.0, max_r)
			var thick_px: float = maxf(14.0, world.boss_hazards.angle[i])
			var diam_r: float = max_r * 2.0
			var span_r: float = diam_r / 64.0
			spr.scale = Vector2(span_r, span_r)
			spr.z_index = 4
			var rmat: ShaderMaterial = _hazard_ring_mats[n]
			spr.material = rmat
			if rmat != null:
				rmat.set_shader_parameter("u_progress", clampf(cur_r / max_r, 0.02, 0.98))
				rmat.set_shader_parameter("u_thickness", clampf(thick_px / max_r, 0.04, 0.40))
				rmat.set_shader_parameter("u_style", float(world.boss_hazards.style[i]))
				rmat.set_shader_parameter("u_time", world.run_time)
				rmat.set_shader_parameter("u_seed", float(i + 1) * 2.17)
				rmat.set_shader_parameter("u_quad_px", Vector2(diam_r, diam_r))
				rmat.set_shader_parameter("u_reduce", vreduce)
		else:
			spr.z_index = 1
			var diam_h: float = maxf(world.boss_hazards.radius[i] * 2.0, 16.0)
			var span: float = diam_h / 64.0
			spr.scale = Vector2(span, span)
			var hm: ShaderMaterial = _hazard_pool_mats[n]
			spr.material = hm
			if hm != null:
				var dur: float = maxf(world.boss_hazards.duration[i], 0.001)
				var progress: float = clampf(world.boss_hazards.elapsed[i] / dur, 0.0, 1.0)
				hm.set_shader_parameter("u_time", world.run_time)
				hm.set_shader_parameter("u_kind", float(hkind))
				hm.set_shader_parameter("u_style", float(world.boss_hazards.style[i]))
				hm.set_shader_parameter("u_state", float(world.boss_hazards.state[i]))
				hm.set_shader_parameter("u_progress", progress)
				hm.set_shader_parameter("u_angle", world.boss_hazards.angle[i])
				hm.set_shader_parameter("u_dir", Vector2(world.boss_hazards.dir_x[i], world.boss_hazards.dir_y[i]))
				hm.set_shader_parameter("u_radius", world.boss_hazards.radius[i])
				hm.set_shader_parameter("u_seed", float(i + 1) * 3.47)
				hm.set_shader_parameter("u_quad_px", Vector2(diam_h, diam_h))
				hm.set_shader_parameter("u_reduce", vreduce)
				if hkind == BossHazardPool.HAZ_PULSE:
					var pillars: Array[Projection] = _pulse_pillar_projections(world, world.boss_hazards.x[i], world.boss_hazards.y[i], world.boss_hazards.radius[i])
					hm.set_shader_parameter("u_pillars0", pillars[0])
					hm.set_shader_parameter("u_pillars1", pillars[1])
					hm.set_shader_parameter("u_pillars2", pillars[2])
					hm.set_shader_parameter("u_pillars3", pillars[3])
				else:
					var empty := Projection(Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO)
					hm.set_shader_parameter("u_pillars0", empty)
					hm.set_shader_parameter("u_pillars1", empty)
					hm.set_shader_parameter("u_pillars2", empty)
					hm.set_shader_parameter("u_pillars3", empty)
		n += 1
	for i: int in range(n, _hazard_sprites.size()):
		_hazard_sprites[i].visible = false


func _sync_laser(world: SimWorld, reduce_vfx: bool) -> void:
	if _laser == null:
		return
	var boss: BossState = world.boss
	var idx: int = boss.enemy_index
	if reduce_vfx or idx < 0 or world.enemies.alive[idx] == 0 or boss.active_attack < 0 or boss.phase == &"none":
		_laser.visible = false
		return
	var def_id: String = world.enemies.def_id[idx]
	if def_id == "":
		_laser.visible = false
		return
	var ai: Dictionary = DictUtil.d(world.catalog.entity(def_id), "ai")
	if String(ai.get("type", "")) != "boss":
		_laser.visible = false
		return
	var attacks: Array = DictUtil.a(ai, "attacks")
	if boss.active_attack >= attacks.size():
		_laser.visible = false
		return
	var atk: Dictionary = attacks[boss.active_attack]
	if String(atk.get("type", "")) != "laser":
		_laser.visible = false
		return
	var bx: float = world.enemies.x[idx]
	var by: float = world.enemies.y[idx]
	var ex: float = boss.laser_end_x
	var ey: float = boss.laser_end_y
	var dx: float = ex - bx
	var dy: float = ey - by
	var length: float = maxf(24.0, sqrt(dx * dx + dy * dy))
	var hit_r: float = float(atk.get("hitRadius", 28.0))
	var width_l: float = hit_r * 3.0
	var tw: float = 64.0
	_laser.visible = true
	_laser.position = Vector2((bx + ex) * 0.5, (by + ey) * 0.5)
	_laser.rotation = atan2(dy, dx)
	_laser.scale = Vector2(length / tw, width_l / tw)
	if _mat_laser != null:
		var laser_style: float = 0.0 if (def_id == "cinder-heart" or def_id == "arch-alchemist") else 1.0
		_mat_laser.set_shader_parameter("u_time", world.run_time)
		_mat_laser.set_shader_parameter("u_channeling", 1.0 if boss.phase == &"channel" else 0.0)
		var dur: float = boss.duration if boss.duration > 0.0 else 1.0
		_mat_laser.set_shader_parameter("u_progress", clampf(boss.elapsed / dur, 0.0, 1.0))
		_mat_laser.set_shader_parameter("u_style", laser_style)
		_mat_laser.set_shader_parameter("u_quad_px", Vector2(length, width_l))
		_mat_laser.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)


func _sync_boss_dash_telegraph(world: SimWorld, reduce_vfx: bool) -> void:
	if _dash_tele_line == null or _dash_tele_ring == null:
		return
	var boss: BossState = world.boss
	var idx: int = boss.enemy_index
	if idx < 0 or world.enemies.alive[idx] == 0 or boss.active_attack < 0 or (boss.phase != &"windup" and boss.phase != &"dash"):
		_dash_tele_line.visible = false
		_dash_tele_ring.visible = false
		return
	var def_id: String = world.enemies.def_id[idx]
	if def_id == "":
		_dash_tele_line.visible = false
		_dash_tele_ring.visible = false
		return
	var attacks: Array = DictUtil.a(DictUtil.d(world.catalog.entity(def_id), "ai"), "attacks")
	if boss.active_attack >= attacks.size():
		_dash_tele_line.visible = false
		_dash_tele_ring.visible = false
		return
	var atk: Dictionary = attacks[boss.active_attack]
	if String(atk.get("type", "")) != "dash_slam":
		_dash_tele_line.visible = false
		_dash_tele_ring.visible = false
		return
	var bpos := Vector2(world.enemies.x[idx], world.enemies.y[idx])
	var dir := Vector2(boss.dash_dir_x, boss.dash_dir_y)
	var dash_len: float = float(atk.get("dashSpeed", 520.0)) * float(atk.get("dashDuration", 0.42))
	var dur: float = maxf(boss.duration, 0.001)
	var prog: float = clampf(boss.elapsed / dur, 0.0, 1.0)
	var rem_frac: float = 1.0 if boss.phase == &"windup" else maxf(0.0, 1.0 - prog)
	var cur_len: float = maxf(24.0, dash_len * rem_frac)
	var end_pos: Vector2 = bpos + dir * (dash_len * rem_frac)
	var slam_r: float = float(atk.get("slamRadius", 96.0))
	var lane_w: float = maxf(world.enemies.radius[idx] * 2.2, 36.0)
	var bstyle: float = 0.0 if (def_id == "cinder-heart" or def_id == "arch-alchemist") else (2.0 if def_id == "viridian-alchemist" else 3.0)
	var hstyle: float = 0.0 if (def_id == "cinder-heart" or def_id == "arch-alchemist") else 2.0

	_dash_tele_line.visible = true
	_dash_tele_line.position = (bpos + end_pos) * 0.5
	_dash_tele_line.rotation = atan2(dir.y, dir.x)
	_dash_tele_line.scale = Vector2(cur_len / 64.0, lane_w / 64.0)
	if _dash_tele_line_mat != null:
		_dash_tele_line_mat.set_shader_parameter("u_time", world.run_time)
		_dash_tele_line_mat.set_shader_parameter("u_channeling", 0.0)
		_dash_tele_line_mat.set_shader_parameter("u_progress", 1.0 if boss.phase == &"dash" else prog)
		_dash_tele_line_mat.set_shader_parameter("u_style", bstyle)
		_dash_tele_line_mat.set_shader_parameter("u_quad_px", Vector2(cur_len, lane_w))
		_dash_tele_line_mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)

	var ring_d: float = slam_r * 2.0
	_dash_tele_ring.visible = true
	_dash_tele_ring.position = end_pos
	_dash_tele_ring.scale = Vector2(ring_d / 64.0, ring_d / 64.0)
	if _dash_tele_ring_mat != null:
		_dash_tele_ring_mat.set_shader_parameter("u_time", world.run_time)
		_dash_tele_ring_mat.set_shader_parameter("u_kind", 0.0)
		_dash_tele_ring_mat.set_shader_parameter("u_style", hstyle)
		_dash_tele_ring_mat.set_shader_parameter("u_state", 0.0)
		_dash_tele_ring_mat.set_shader_parameter("u_progress", 1.0 if boss.phase == &"dash" else prog)
		_dash_tele_ring_mat.set_shader_parameter("u_radius", slam_r)
		_dash_tele_ring_mat.set_shader_parameter("u_seed", float(idx + 1) * 4.13)
		_dash_tele_ring_mat.set_shader_parameter("u_quad_px", Vector2(ring_d, ring_d))
		_dash_tele_ring_mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)


func _pulse_pillar_projections(world: SimWorld, px: float, py: float, pulse_radius: float) -> Array[Projection]:
	var zero := Projection(Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO)
	var mats: Array[Projection] = [zero, zero, zero, zero]
	var candidates: Array[Dictionary] = []
	for i: int in world.obstacles.cap:
		if world.obstacles.alive[i] == 0:
			continue
		var obs: SimObstacle = world.obstacles.items[i]
		if not SimObstacles.blocks_los(world, obs):
			continue
		var ox: float = obs.x - px
		var oy: float = obs.y - py
		var cover_r: float = obs.radius + EnemyPool.PILLAR_COVER_EXTRA_RADIUS
		var max_dist: float = pulse_radius + cover_r
		var dist_sq: float = ox * ox + oy * oy
		if dist_sq > max_dist * max_dist:
			continue
		candidates.append({
			"dist_sq": dist_sq,
			"vec": Vector4(ox, oy, cover_r, 1.0),
		})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["dist_sq"]) < float(b["dist_sq"])
	)
	var count: int = mini(16, candidates.size())
	for slot: int in count:
		var mat_i: int = slot >> 2
		var col: int = slot & 3
		var v: Vector4 = candidates[slot]["vec"]
		var mat: Projection = mats[mat_i]
		match col:
			0:
				mat.x = v
			1:
				mat.y = v
			2:
				mat.z = v
			_:
				mat.w = v
		mats[mat_i] = mat
	return mats


func _sync_gems(world: SimWorld) -> void:
	var counts: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
	for i: int in world.gems.cap:
		if world.gems.alive[i] == 0:
			continue
		var k: int = clampi(int(world.gems.kind[i]), 0, 3)
		counts[k] += 1
	for k: int in _gem_layers.size():
		var mm: MultiMesh = _gem_layers[k].multimesh
		if mm.instance_count < counts[k]:
			mm.instance_count = maxi(64, counts[k])
		mm.visible_instance_count = counts[k]
	var cursors: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
	for i: int in world.gems.cap:
		if world.gems.alive[i] == 0:
			continue
		var k: int = clampi(int(world.gems.kind[i]), 0, 3)
		var slot: int = cursors[k]
		_gem_layers[k].multimesh.set_instance_transform_2d(slot, Transform2D(0.0, Vector2(world.gems.x[i], world.gems.y[i])))
		cursors[k] = slot + 1


func _sync_lores(world: SimWorld) -> void:
	while _lore_sprites.size() < world.lores.cap:
		var glow := Sprite2D.new()
		glow.texture = _radial(Color(1.0, 0.83, 0.35, 0.4), 24)
		glow.z_index = 2
		world_root.add_child(glow)
		_lore_glows.append(glow)
		var spr := Sprite2D.new()
		spr.texture = _load_pickup_tex("pickups/treatise-scroll.png", 16, Color("ffd35a"))
		spr.z_index = 3
		world_root.add_child(spr)
		_lore_sprites.append(spr)
	for i: int in world.lores.cap:
		var glow: Sprite2D = _lore_glows[i]
		var spr: Sprite2D = _lore_sprites[i]
		var on: bool = world.lores.alive[i] != 0
		glow.visible = on
		spr.visible = on
		if not on:
			continue
		var pos := Vector2(world.lores.x[i], world.lores.y[i])
		glow.position = pos
		spr.position = pos
		spr.scale = Vector2(1.5, 1.5)
		glow.scale = Vector2(1.6 + 0.2 * sin(world.run_time * 5.0), 1.6)


func _clamp_arena_camera(world: SimWorld, focus: Vector2) -> Vector2:
	var zx: float = camera.zoom.x if absf(camera.zoom.x) > 0.0001 else 1.0
	var zy: float = camera.zoom.y if absf(camera.zoom.y) > 0.0001 else 1.0
	var view: Vector2 = get_viewport_rect().size
	var half := Vector2(view.x / zx, view.y / zy) * 0.5
	if world.arena_shape == "circle":
		var margin: float = 32.0
		var max_r: float = maxf(0.0, world.arena_radius - minf(half.x, half.y) + margin)
		var dist: float = focus.length()
		if dist > max_r and dist > 0.001:
			return focus * (max_r / dist)
		return focus
	var bounds: Dictionary = world.catalog.world
	var arena := Rect2(0.0, 0.0, float(bounds.get("width", 6000.0)), float(bounds.get("height", 6000.0)))
	return Vector2(
		_clamp_camera_axis(focus.x, arena.position.x, arena.end.x, half.x),
		_clamp_camera_axis(focus.y, arena.position.y, arena.end.y, half.y),
	)


func _clamp_camera_axis(value: float, lo: float, hi: float, half: float) -> float:
	var min_c: float = lo + half
	var max_c: float = hi - half
	if min_c > max_c:
		return (lo + hi) * 0.5
	return clampf(value, min_c, max_c)


func _view_rect() -> Rect2:
	var size: Vector2 = get_viewport_rect().size / camera.zoom
	return Rect2(camera.position - size * 0.5, size)


func _draw() -> void:
	var app := get_node_or_null("/root/App")
	if app == null or app.world == null:
		draw_rect(Rect2(-2000, -1200, 4000, 2400), Color(0.07, 0.05, 0.06), true)
		return
	var world: SimWorld = app.world
	var biome: String = ArenaBiome.from_stage(String(SimLoop.current_stage(world).get("id", "")))
	if world.teleporter_state != &"hidden" and not _circle.visible:
		draw_circle(Vector2(world.teleporter_x, world.teleporter_y), SimLoop.effective_teleporter_radius(world), Color(0.77, 0.64, 0.35, 0.18))
	if world.portal_open and _portal_sprites.is_empty():
		var color := Color(0.9, 0.75, 0.2, 0.45) if SimLoop.can_seal(world) or biome == "cinder" else Color(0.87, 0.96, 1.0, 0.4)
		draw_circle(Vector2(world.portal_x, world.portal_y), float(world.catalog.loop.get("portalRadius", 70.0)), color)
	_draw_telegraphs(world, biome)


func _draw_telegraphs(world: SimWorld, biome: String) -> void:
	var flash: bool = int(floor(world.run_time * 12.0)) % 2 == 0
	var line: Color = Color.WHITE if flash else (Color("ff7a3a") if biome == "cinder" else Color("55ffff"))
	_draw_player_buff_rings(world)
	_draw_obstacle_telegraphs(world, flash)
	_draw_zone_telegraphs(world, flash)
	_draw_spire_tethers(world, flash)
	_draw_boss_dash_telegraph(world, flash)
	_draw_enemy_telegraphs(world, line, flash)
	_draw_arcs()


func _draw_player_buff_rings(world: SimWorld) -> void:
	var ppos := Vector2(world.player.x, world.player.y)
	if world.player.parry_remain > 0.0:
		draw_arc(ppos, world.player.radius + 7.0, 0.0, TAU, 24, Color("dff6ff"), 2.0)
	if world.player.bulwark_remain > 0.0:
		draw_arc(ppos, world.player.radius + 9.0, -PI * 0.65, PI * 0.65, 20, Color("ffb347"), 2.5)
	if world.player.bell_armor_remain > 0.0:
		draw_arc(ppos, world.player.radius + 5.0, 0.0, TAU, 24, Color(0.9, 0.78, 0.42, 0.55), 1.5)


func _draw_obstacle_telegraphs(world: SimWorld, flash: bool) -> void:
	var geode_dur: float = maxf(float(DictUtil.d(world.catalog.loop, "mercuryGeode").get("collapseDuration", 12.0)), 0.001)
	var mono_cfg: Dictionary = DictUtil.d(world.catalog.obstacles, "sealedMonolith")
	var mb_delay: float = maxf(0.01, float(mono_cfg.get("miniBossSpawnDelay", 9.0)))
	for i: int in world.obstacles.cap:
		if world.obstacles.alive[i] == 0:
			continue
		var obs: SimObstacle = world.obstacles.items[i]
		var opos := Vector2(obs.x, obs.y)
		if obs.type == &"geode" and obs.state == &"intact" and obs.collapse_timer >= 0.0:
			var frac: float = clampf(obs.collapse_timer / geode_dur, 0.0, 1.0)
			var gcol := Color("ff5533") if obs.collapse_timer < 4.0 and flash else Color("7ad4ff")
			draw_arc(opos, obs.radius + 8.0, -PI * 0.5, -PI * 0.5 + TAU * frac, 20, gcol, 2.0)
		elif obs.type == &"rift_pillar":
			if obs.state == &"rift_open" and not obs.mini_boss_spawned:
				var prog: float = clampf(1.0 - obs.mini_boss_timer / mb_delay, 0.0, 1.0)
				var pulse_a: float = 0.55 + 0.35 * sin(world.run_time * 8.0)
				draw_arc(opos, obs.radius + 14.0, 0.0, TAU, 28, Color(0.10, 0.20, 0.25, 0.45), 3.0)
				draw_arc(opos, obs.radius + 14.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 28, Color(0.47, 1.0, 1.0, pulse_a), 3.0)


func _find_obstacle_by_id(world: SimWorld, obs_id: int) -> SimObstacle:
	if obs_id <= 0 or world.obstacles == null:
		return null
	for i: int in world.obstacles.cap:
		if world.obstacles.alive[i] != 0 and world.obstacles.items[i].id == obs_id:
			return world.obstacles.items[i]
	return null


func _draw_zone_telegraphs(world: SimWorld, _flash: bool) -> void:
	for i: int in world.zones.cap:
		if world.zones.alive[i] == 0:
			continue
		var k: int = world.zones.kind[i]
		var zpos := Vector2(world.zones.x[i], world.zones.y[i])
		if k == ZonePool.ZONE_PRISM:
			var pr: float = world.zones.radius[i]
			draw_arc(zpos, pr, 0.0, TAU, 16, Color(0.76, 0.64, 1.0, 0.45), 1.5)


func _draw_spire_tethers(world: SimWorld, flash: bool) -> void:
	var b_idx: int = world.boss.enemy_index
	if b_idx < 0 or world.enemies.alive[b_idx] == 0:
		return
	var bpos := Vector2(world.enemies.x[b_idx], world.enemies.y[b_idx])
	for s: int in world.enemies.cap:
		if world.enemies.alive[s] == 0 or world.enemies.def_id[s] != "voltaic-spire":
			continue
		var spos := Vector2(world.enemies.x[s], world.enemies.y[s])
		var outer := Color(0.95, 0.78, 0.25, 0.55) if flash else Color(0.35, 0.85, 1.0, 0.55)
		var core := Color("fff8d6") if flash else Color("7ae8ff")
		draw_line(bpos, spos, outer, 6.0)
		draw_line(bpos, spos, core, 2.0)


func _draw_boss_dash_telegraph(_world: SimWorld, _flash: bool) -> void:
	pass


func _draw_enemy_telegraphs(world: SimWorld, line: Color, flash: bool) -> void:
	var pop: float = float(DictUtil.d(world.catalog.loop, "noxious").get("popRadius", 48.0))
	for i: int in world.enemies.cap:
		if world.enemies.alive[i] == 0:
			continue
		var epos := Vector2(world.enemies.x[i], world.enemies.y[i])
		if world.enemies.corpse_remain[i] > 0.0:
			draw_arc(epos, pop, 0.0, TAU, 24, Color("33cc66") if not flash else Color("ccffdd"), 2.0)
		if world.enemies.ai_state[i] == EnemyPool.AI_STATE_STUN:
			var star_ang: float = world.run_time * 6.0
			var head_pos := epos + Vector2(0.0, -world.enemies.radius[i] - 8.0)
			for s: int in 3:
				var sa: float = star_ang + float(s) * (TAU / 3.0)
				draw_circle(head_pos + Vector2(cos(sa) * 7.0, sin(sa) * 3.0), 2.0, Color("ffe870"))
		if world.enemies.role[i] == EnemyPool.ROLE_ELITE and world.enemies.affix[i] == "chain_lightning":
			var orbit_r: float = world.enemies.radius[i] + 4.0
			for sp: int in 3:
				var sang: float = world.run_time * 4.5 + float(sp) * (TAU / 3.0)
				var sp_pos := epos + Vector2(floor(cos(sang) * orbit_r), floor(sin(sang) * orbit_r))
				draw_rect(Rect2(sp_pos - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), Color("77ffff") if (sp % 2 == 0 or flash) else Color("5ec8d4"), true)
			if world.enemies.chain_cd[i] < 0.0:
				var tpos := Vector2(world.enemies.aim_x[i], world.enemies.aim_y[i])
				var c_col := Color("f5d76e") if flash else Color("5ec8d4")
				draw_dashed_line(epos, tpos, Color(c_col.r, c_col.g, c_col.b, 0.72), 1.0, 5.0)
		var def_id: String = world.enemies.def_id[i]
		if def_id == "":
			continue
		var ai: Dictionary = DictUtil.d(world.catalog.entity(def_id), "ai")
		var ai_type: String = String(ai.get("type", ""))
		if ai_type == "charger" and world.enemies.ai_state[i] == EnemyPool.AI_STATE_ACTIVE:
			var c_col2 := Color(1.0, 0.45, 0.16, 0.55)
			draw_line(epos, Vector2(world.enemies.aim_x[i], world.enemies.aim_y[i]), c_col2, 2.0)
			continue
		if world.enemies.windup[i] <= 0.0:
			continue
		if ai_type == "sniper":
			var laser: Color = Color("ff2244") if flash else Color("4488ff")
			var dx: float = world.enemies.aim_x[i] - epos.x
			var dy: float = world.enemies.aim_y[i] - epos.y
			var aim_len: float = sqrt(dx * dx + dy * dy)
			if aim_len <= 0.001:
				continue
			var far := Vector2(epos.x + (dx / aim_len) * 980.0, epos.y + (dy / aim_len) * 980.0)
			draw_line(epos, far, laser, 2.0)
		elif ai_type == "charger":
			var cdx: float = world.enemies.aim_x[i] - epos.x
			var cdy: float = world.enemies.aim_y[i] - epos.y
			var clen: float = sqrt(cdx * cdx + cdy * cdy)
			if clen > 0.001:
				var ux: float = cdx / clen
				var uy: float = cdy / clen
				var rush_len: float = float(ai.get("dashSpeed", 540.0)) * float(ai.get("dashDuration", 0.48)) + world.enemies.radius[i]
				var end_pt := epos + Vector2(ux * rush_len, uy * rush_len)
				var lane_w: float = world.enemies.radius[i] * 2.0
				draw_line(epos, end_pt, Color(1.0, 0.36, 0.14, 0.24), lane_w)
				var rail := Color("ffaa44") if flash else Color("ff4422")
				var perp := Vector2(-uy, ux) * (lane_w * 0.5)
				draw_line(epos + perp, end_pt + perp, rail, 1.5)
				draw_line(epos - perp, end_pt - perp, rail, 1.5)
		elif ai_type == "hexer":
			var tpos := Vector2(world.enemies.aim_x[i], world.enemies.aim_y[i])
			var hex_r: float = float(ai.get("hexRadius", 44.0))
			var hcol := Color("e4b8ff") if flash else Color("9855e8")
			draw_line(epos, tpos, Color(hcol.r, hcol.g, hcol.b, 0.45), 1.5)
			draw_arc(tpos, hex_r, 0.0, TAU, 20, hcol, 1.5)
		elif ai_type == "rift_warden" and world.enemies.anim_name[i] == "attack-nova":
			var nr: float = float(ai.get("riftNovaRadius", 110.0))
			draw_arc(epos, nr, 0.0, TAU, 28, Color("77ffff") if flash else Color("e84a5f"), 2.0)
		elif ai_type != "boss" and ai_type != "cleaver" and ai_type != "rift_warden":
			draw_line(epos, Vector2(world.enemies.aim_x[i], world.enemies.aim_y[i]), line, 1.5)


func _draw_arcs() -> void:
	for i: int in ARC_CAP:
		if _arc_life[i] <= 0.0:
			continue
		var t: float = clampf(_arc_life[i] / maxf(_arc_max[i], 0.001), 0.0, 1.0)
		var p0 := Vector2(_arc_x0[i], _arc_y0[i])
		var p1 := Vector2(_arc_x1[i], _arc_y1[i])
		var d: Vector2 = p1 - p0
		var dist: float = d.length()
		if dist < 1.0:
			continue
		var perp := Vector2(-d.y, d.x) / dist
		var c: Color = _arc_colors[i]
		c.a = t
		var pts := PackedVector2Array()
		pts.append(p0)
		var segs: int = 5
		for k: int in range(1, segs):
			var frac: float = float(k) / float(segs)
			var jitter: float = sin(float(i * 17 + k * 23) + _arc_life[i] * 55.0) * 10.0
			pts.append(p0.lerp(p1, frac) + perp * jitter)
		pts.append(p1)
		for k: int in pts.size() - 1:
			draw_line(pts[k], pts[k + 1], Color(c.r, c.g, c.b, t * 0.45), 5.0)
			draw_line(pts[k], pts[k + 1], Color(1.0, 0.98, 0.85, t), 1.8)


func _shake_for_fx(kind: int, tint: int) -> float:
	match kind:
		FxIds.HURT:
			return 6.0
		FxIds.CRUCIBLE_IMPACT:
			return 10.0 if tint == 0xFF4422 else 8.0
		FxIds.CENSER_IMPACT:
			return 7.0 if tint == 0xFF4422 else 5.0
		FxIds.TETHER_LATCH:
			return 5.0
		FxIds.STRIKE:
			return 6.0
		FxIds.RITUAL_TIER_1:
			return 1.8
		FxIds.RITUAL_TIER_2:
			return 2.8
		FxIds.RITUAL_RUPTURE:
			return 9.5
		FxIds.OVERHEAT_BACKFIRE:
			return 8.5
		FxIds.CRITICAL_VENT:
			return 5.5
		FxIds.VENT_ERUPT:
			return 0.0
		FxIds.BOSS_EMERGE:
			return 7.5
		FxIds.ALCHEMY_FLASH:
			return 6.5
		FxIds.ALCHEMY_FROST:
			return 5.0
		FxIds.GEODE_CRACK:
			return 5.0
		FxIds.PARRY_REFLECT:
			return 4.5
		FxIds.VOLATILE_EXPLODE:
			return 7.5
		FxIds.DEATH:
			# Enemy kill (0xFFD35A) and noxious pop (0x66FF88) do not shake.
			if tint == 0xFFD35A or tint == 0x66FF88:
				return 0.0
			return 6.0
		_:
			return 0.0


func _consume_fx(app: Node) -> void:
	var world: SimWorld = app.world
	var reduce_vfx: bool = bool(app.settings.reduce_vfx)
	for i: int in world.fx.count:
		var kind: int = int(world.fx.kind[i])
		var tint: int = int(world.fx.tint[i])
		var fx_x: float = world.fx.x[i]
		var fx_y: float = world.fx.y[i]
		var fx_r: float = world.fx.radius[i]
		if app.settings.screenshake and not reduce_vfx:
			_shake = maxf(_shake, _shake_for_fx(kind, tint))
		match kind:
			FxIds.HURT:
				_hurt_flash = 1.0
			FxIds.DASH, FxIds.FURNACE_RUSH, FxIds.ASH_STEP, FxIds.AETHER_BLINK:
				_spawn_dash_ghost(world, true)
			FxIds.CENSER_IMPACT:
				_spawn_impact(fx_x, fx_y, 0.0, fx_r, 0.34, tint == 0xFF4422, 0.0)
			FxIds.CRUCIBLE_IMPACT:
				if tint == 0xDFF6FF:
					_spawn_impact(fx_x, fx_y, 4.0, fx_r, 0.48, false, 6.0)
				else:
					_spawn_impact(fx_x, fx_y, 1.0, fx_r, 0.48, tint == 0xFF4422, 0.0)
			FxIds.TETHER_LATCH:
				_spawn_impact(fx_x, fx_y, 2.0, fx_r, 0.38, tint == 0xFF4422, 5.0)
			FxIds.RITUAL_TIER_1:
				_tier_pulse_max = 0.48
				_tier_pulse_life = 0.48
			FxIds.RITUAL_TIER_2:
				_tier_pulse_max = 0.56
				_tier_pulse_life = 0.56
			FxIds.RITUAL_RUPTURE:
				_tier_pulse_max = 0.70
				_tier_pulse_life = 0.70
				_spawn_impact(fx_x, fx_y, 5.0, clampf(fx_r * 0.55, 90.0, 140.0), 0.52, false, _biome_fx_ramp_style(world))
			FxIds.OVERHEAT_BACKFIRE:
				_spawn_impact(fx_x, fx_y, 5.0, maxf(fx_r, 75.0), 0.42, true, 0.0)
			FxIds.CRITICAL_VENT:
				_spawn_impact(fx_x, fx_y, 5.0, maxf(fx_r, 75.0), 0.36, false, 5.0)
			FxIds.VENT_ERUPT, FxIds.BOSS_EMERGE:
				pass
			FxIds.ALCHEMY_FLASH:
				_spawn_impact(fx_x, fx_y, 1.0, maxf(fx_r, 75.0), 0.42, true, 0.0)
			FxIds.ALCHEMY_FROST:
				_spawn_impact(fx_x, fx_y, 2.0, maxf(fx_r, 75.0), 0.42, false, 1.0)
			FxIds.GEODE_CRACK:
				_spawn_impact(fx_x, fx_y, 0.0, maxf(fx_r, 48.0), 0.36, false, 1.0)
			FxIds.PARRY_REFLECT:
				_spawn_impact(fx_x, fx_y, 2.0, maxf(fx_r, 32.0), 0.28, false, 5.0)
			FxIds.STRIKE, FxIds.CENSURE_BELL, FxIds.FLAIL_SWING:
				if fx_r > 0.0:
					_spawn_impact(fx_x, fx_y, 0.0, fx_r, 0.32, false, 0.0)
			FxIds.GEYSER_BURST:
				_spawn_geyser_burst(fx_x, fx_y, float(tint), maxf(fx_r, 48.0), 0.54)
			FxIds.LIGHTNING_STRIKE:
				_spawn_lightning_impact(fx_x, fx_y)
			FxIds.PHOSPHOR_BLAST:
				_spawn_impact(fx_x, fx_y, 3.0, maxf(fx_r, 55.0), 0.34, false, 0.0)
			FxIds.MONOLITH_RIFT_OPENED:
				_spawn_impact(fx_x, fx_y, 2.0, maxf(fx_r, 90.0), 0.48, false, 1.0)
			FxIds.SEAL_ANCHOR_BROKEN:
				var pillar: SimObstacle = _find_obstacle_by_id(world, tint)
				if pillar != null:
					_spawn_arc(fx_x, fx_y, pillar.x, pillar.y - 24.0, Color("77ffff"), 0.75)
				_spawn_impact(fx_x, fx_y, 2.0, maxf(fx_r, 42.0), 0.36, false, 1.0)
			FxIds.RELIC_UNLOCKED:
				_spawn_impact(fx_x, fx_y, 0.0, 48.0, 0.36, false, 5.0)
			FxIds.VOLATILE_EXPLODE:
				_spawn_volatile_explosion(fx_x, fx_y, float(tint), maxf(fx_r, 96.0), 0.52)
			FxIds.LIGHTNING_WINDUP:
				pass
			FxIds.HIT, FxIds.MUZZLE, FxIds.DEATH, FxIds.GEM, FxIds.ESSENCE_PICKUP:
				_spawn_spark(fx_x, fx_y, kind, tint)
	var bus := get_node_or_null("/root/GameAudio")
	if bus != null:
		var lx: float = world.player.x
		var ly: float = world.player.y
		for i: int in world.fx.count:
			var dist: float = Vector2(world.fx.x[i] - lx, world.fx.y[i] - ly).length()
			bus.play_fx(int(world.fx.kind[i]), int(world.fx.tint[i]), dist)


func _step_dash_trail(world: SimWorld, dt: float, _biome: String, reduce_vfx: bool) -> void:
	_ghost_cd = maxf(0.0, _ghost_cd - dt)
	var px: float = world.player.x
	var py: float = world.player.y
	if not _trail_inited:
		_trail_inited = true
		_trail_px = px
		_trail_py = py
		return
	if reduce_vfx:
		_trail_px = px
		_trail_py = py
		return
	var dashing: bool = world.player.dash_remain > 0.0
	var moving: bool = absf(_last_move_x) + absf(_last_move_y) > 0.0
	var pdist: float = Vector2(px - _trail_px, py - _trail_py).length()
	var pspeed: float = pdist / dt if dt > 0.0 else 0.0
	if _ghost_cd <= 0.0 and (dashing or (moving and pspeed > TRAIL_SPEED)):
		_ghost_cd = DASH_GHOST_CD if dashing else MOVE_GHOST_CD
		_spawn_dash_ghost(world, dashing)
	_trail_px = px
	_trail_py = py


func _spawn_dash_ghost(world: SimWorld, dashing: bool) -> void:
	for i: int in GHOST_CAP:
		if _ghost_life[i] > 0.0:
			continue
		var life: float = 0.24 if dashing else 0.16
		_ghost_life[i] = life
		_ghost_max[i] = life
		_ghost_init_a[i] = 0.55 if dashing else 0.38
		_ghosts[i].texture = player_sprite.texture
		_ghosts[i].position = Vector2(world.player.x, world.player.y)
		_ghosts[i].flip_h = player_sprite.flip_h
		_ghosts[i].visible = true
		var sid: String = String(world.survivor.get("id", ""))
		var biome: String = ArenaBiome.from_stage(String(SimLoop.current_stage(world).get("id", "")))
		var tint := Color(1.0, 0.78, 0.47, 1.0) if sid == "penitent" or sid == "flagellant" else Color(1.0, 0.63, 0.38, 1.0)
		if sid == "astromancer":
			tint = Color(0.68, 0.52, 1.0, 1.0)
		elif sid != "penitent" and sid != "flagellant" and biome != "cinder":
			tint = Color(0.47, 0.8, 1.0, 1.0)
		_ghosts[i].modulate = Color(1, 1, 1, _ghost_init_a[i])
		if _ghosts[i].material is ShaderMaterial:
			var sm: ShaderMaterial = _ghosts[i].material as ShaderMaterial
			sm.set_shader_parameter("tint", Color(tint.r, tint.g, tint.b, _ghost_init_a[i]))
			sm.set_shader_parameter("u_progress", 1.0)
			sm.set_shader_parameter("u_dash", 1.0 if dashing else 0.35)
		return


func _biome_fx_ramp_style(world: SimWorld) -> float:
	var stage_id: String = String(SimLoop.current_stage(world).get("id", ""))
	if stage_id == "rime-dock" or stage_id == "glacial-tomb":
		return 1.0
	if stage_id == "putrid-conservatory":
		return 2.0
	if stage_id == "fulmination-foundry":
		return 3.0
	if stage_id == "aether-vault":
		return 4.0
	if stage_id == "prima-materia-core":
		return 5.0
	return 0.0


func _spawn_impact(px: float, py: float, kind: float, radius: float, duration: float, is_crit: bool, style: float = 0.0) -> void:
	var slot: int = -1
	var oldest: float = -1.0
	for i: int in IMPACT_CAP:
		if _impact_life[i] <= 0.0:
			slot = i
			break
		var spent: float = 1.0 - clampf(_impact_life[i] / maxf(_impact_max[i], 0.001), 0.0, 1.0)
		if spent > oldest:
			oldest = spent
			slot = i
	if slot < 0:
		return
	_impact_life[slot] = duration
	_impact_max[slot] = duration
	var spr: Sprite2D = _impact_sprites[slot]
	var rad: float = maxf(radius, 16.0)
	var size: float = rad * (2.6 if kind >= 0.5 else 2.8)
	spr.position = Vector2(px, py)
	spr.visible = true
	_fit_sprite(spr, size, size)
	var mat: ShaderMaterial = _impact_mats[slot]
	mat.set_shader_parameter("u_progress", 0.0)
	mat.set_shader_parameter("u_kind", kind)
	mat.set_shader_parameter("u_style", style)
	mat.set_shader_parameter("u_is_crit", 1.0 if is_crit else 0.0)
	mat.set_shader_parameter("u_seed", float(slot + 1) * 11.37)
	mat.set_shader_parameter("u_time", 0.0)
	mat.set_shader_parameter("u_quad_px", Vector2(size, size))


func _spawn_geyser_burst(px: float, py: float, style: float, radius: float, duration: float) -> void:
	var slot: int = -1
	var oldest: float = -1.0
	for i: int in GEYSER_CAP:
		if _geyser_life[i] <= 0.0:
			slot = i
			break
		var spent: float = 1.0 - clampf(_geyser_life[i] / maxf(_geyser_max[i], 0.001), 0.0, 1.0)
		if spent > oldest:
			oldest = spent
			slot = i
	if slot < 0:
		return
	_geyser_life[slot] = duration
	_geyser_max[slot] = duration
	var quad_w: float = maxf(radius, 32.0) * 2.48
	var quad_h: float = quad_w * 1.41176
	var off_y: float = -0.1875 * 64.0
	var sc := Vector2(quad_w / 64.0, quad_h / 64.0)
	var gseed: float = float(slot + 1) * 7.19 + px * 0.013

	var gg: Sprite2D = _geyser_grounds[slot]
	gg.position = Vector2(px, py)
	gg.offset = Vector2(0.0, off_y)
	gg.scale = sc
	gg.visible = true
	var gmat: ShaderMaterial = _geyser_ground_mats[slot]
	if gmat != null:
		gmat.set_shader_parameter("u_progress", 0.0)
		gmat.set_shader_parameter("u_style", style)
		gmat.set_shader_parameter("u_seed", gseed)
		gmat.set_shader_parameter("u_time", 0.0)
		gmat.set_shader_parameter("u_quad_px", Vector2(quad_w, quad_h))
		gmat.set_shader_parameter("u_layer", 0.0)

	var go: Sprite2D = _geyser_overlays[slot]
	go.position = Vector2(px, py)
	go.offset = Vector2(0.0, off_y)
	go.scale = sc
	go.visible = true
	var omat: ShaderMaterial = _geyser_overlay_mats[slot]
	if omat != null:
		omat.set_shader_parameter("u_progress", 0.0)
		omat.set_shader_parameter("u_style", style)
		omat.set_shader_parameter("u_seed", gseed)
		omat.set_shader_parameter("u_time", 0.0)
		omat.set_shader_parameter("u_quad_px", Vector2(quad_w, quad_h))
		omat.set_shader_parameter("u_layer", 1.0)


func _spawn_spark(px: float, py: float, kind: int, tint: int = 0) -> void:
	for i: int in SPARK_CAP:
		if _spark_life[i] > 0.0:
			continue
		_spark_life[i] = 0.14 if (kind == FxIds.GEM or kind == FxIds.ESSENCE_PICKUP) else 0.18
		if kind == FxIds.GEM or kind == FxIds.ESSENCE_PICKUP:
			_sparks[i].texture = _pickup_spark_tex if _pickup_spark_tex != null else _placeholder(Color(0.55, 0.9, 1.0), 6)
			_sparks[i].texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_sparks[i].position = Vector2(px, py)
			_sparks[i].visible = true
			if kind == FxIds.ESSENCE_PICKUP:
				_sparks[i].modulate = Color("e84a5f")
			elif tint != 0:
				_sparks[i].modulate = Color(
					float((tint >> 16) & 0xFF) / 255.0,
					float((tint >> 8) & 0xFF) / 255.0,
					float(tint & 0xFF) / 255.0,
					1.0,
				)
			else:
				_sparks[i].modulate = Color("8ce8ff")
			return
		var id: String = "hit"
		if kind == FxIds.MUZZLE:
			id = "muzzle"
		elif kind == FxIds.DEATH:
			id = "death"
		_sparks[i].texture = _fx_texture(id)
		if _sparks[i].texture == null:
			_sparks[i].texture = _placeholder(Color(1.0, 0.8, 0.3), 8)
		_sparks[i].position = Vector2(px, py)
		_sparks[i].visible = true
		_sparks[i].modulate = Color.WHITE
		return


func _spawn_arc(x0: float, y0: float, x1: float, y1: float, color: Color, dur: float) -> void:
	for i: int in ARC_CAP:
		if _arc_life[i] > 0.0:
			continue
		_arc_x0[i] = x0
		_arc_y0[i] = y0
		_arc_x1[i] = x1
		_arc_y1[i] = y1
		_arc_life[i] = dur
		_arc_max[i] = dur
		_arc_colors[i] = color
		return


func _clear_arcs() -> void:
	for i: int in ARC_CAP:
		_arc_life[i] = 0.0


func _step_arcs(dt: float) -> void:
	for i: int in ARC_CAP:
		if _arc_life[i] > 0.0:
			_arc_life[i] = maxf(0.0, _arc_life[i] - dt)


func _step_ghosts(dt: float) -> void:
	for i: int in GHOST_CAP:
		if _ghost_life[i] <= 0.0:
			_ghosts[i].visible = false
			continue
		_ghost_life[i] -= dt
		var t: float = clampf(_ghost_life[i] / maxf(_ghost_max[i], 0.001), 0.0, 1.0)
		_ghosts[i].modulate.a = t * _ghost_init_a[i]
		if _ghosts[i].material is ShaderMaterial:
			(_ghosts[i].material as ShaderMaterial).set_shader_parameter("u_progress", t)
		if _ghost_life[i] <= 0.0:
			_ghosts[i].visible = false


func _step_impacts(dt: float, run_time: float, reduce_vfx: bool) -> void:
	for i: int in IMPACT_CAP:
		if reduce_vfx or _impact_life[i] <= 0.0:
			_impact_sprites[i].visible = false
			if reduce_vfx:
				_impact_life[i] = 0.0
			continue
		_impact_life[i] -= dt
		var progress: float = 1.0 - clampf(_impact_life[i] / maxf(_impact_max[i], 0.001), 0.0, 1.0)
		var mat: ShaderMaterial = _impact_mats[i]
		mat.set_shader_parameter("u_progress", progress)
		mat.set_shader_parameter("u_time", run_time)
		if _impact_life[i] <= 0.0:
			_impact_sprites[i].visible = false
	for i: int in VOL_EXP_CAP:
		if reduce_vfx or _vol_exp_life[i] <= 0.0:
			_vol_exp_sprites[i].visible = false
			if reduce_vfx:
				_vol_exp_life[i] = 0.0
			continue
		_vol_exp_life[i] -= dt
		var vprog: float = 1.0 - clampf(_vol_exp_life[i] / maxf(_vol_exp_max[i], 0.001), 0.0, 1.0)
		var vmat: ShaderMaterial = _vol_exp_mats[i]
		if vmat != null:
			vmat.set_shader_parameter("u_progress", vprog)
		if _vol_exp_life[i] <= 0.0:
			_vol_exp_sprites[i].visible = false


func _spawn_volatile_explosion(px: float, py: float, style: float, radius: float, duration: float) -> void:
	var slot: int = 0
	var best_spent: float = -1.0
	for i: int in VOL_EXP_CAP:
		if _vol_exp_life[i] <= 0.0:
			slot = i
			break
		var spent: float = 1.0 - clampf(_vol_exp_life[i] / maxf(_vol_exp_max[i], 0.001), 0.0, 1.0)
		if spent > best_spent:
			best_spent = spent
			slot = i
	_vol_exp_life[slot] = duration
	_vol_exp_max[slot] = duration
	var spr: Sprite2D = _vol_exp_sprites[slot]
	spr.visible = true
	spr.position = Vector2(px, py)
	var span: float = radius * 2.25
	spr.scale = Vector2(span / 64.0, span / 64.0)
	var mat: ShaderMaterial = _vol_exp_mats[slot]
	if mat != null:
		mat.set_shader_parameter("u_progress", 0.0)
		mat.set_shader_parameter("u_style", style)
		mat.set_shader_parameter("u_seed", float(slot) * 3.17 + fmod(absf(px + py), 17.0))


func _hazard_style_for_theme(theme: String) -> float:
	match theme:
		"rime":
			return 1.0
		"glacial":
			return 2.0
		"foundry":
			return 3.0
		"putrid":
			return 4.0
		"aether":
			return 5.0
		"prima":
			return 6.0
		_:
			return 0.0


func _prop_vfx_kind(vfx_type: String) -> float:
	match vfx_type:
		"coil_arc":
			return 1.0
		"frost_mist":
			return 2.0
		"vitriol_fume":
			return 3.0
		"astral_aura":
			return 4.0
		_:
			return 0.0


func _prop_vfx_glow_color(vfx_type: String) -> Color:
	match vfx_type:
		"coil_arc":
			return Color(1.0, 0.78, 0.28, 0.24)
		"frost_mist":
			return Color(0.55, 0.85, 1.0, 0.18)
		"vitriol_fume":
			return Color(0.42, 0.92, 0.45, 0.22)
		"astral_aura":
			return Color(0.72, 0.52, 1.0, 0.24)
		_:
			return Color(1.0, 0.48, 0.14, 0.24)


func _step_geysers(dt: float, run_time: float, reduce_vfx: bool) -> void:
	var vreduce: float = 1.0 if reduce_vfx else 0.0
	for i: int in GEYSER_CAP:
		if reduce_vfx or _geyser_life[i] <= 0.0:
			_geyser_grounds[i].visible = false
			_geyser_overlays[i].visible = false
			if reduce_vfx:
				_geyser_life[i] = 0.0
			continue
		_geyser_life[i] -= dt
		var progress: float = 1.0 - clampf(_geyser_life[i] / maxf(_geyser_max[i], 0.001), 0.0, 1.0)
		var gmat: ShaderMaterial = _geyser_ground_mats[i]
		if gmat != null:
			gmat.set_shader_parameter("u_progress", progress)
			gmat.set_shader_parameter("u_time", run_time)
			gmat.set_shader_parameter("u_reduce", vreduce)
		var omat: ShaderMaterial = _geyser_overlay_mats[i]
		if omat != null:
			omat.set_shader_parameter("u_progress", progress)
			omat.set_shader_parameter("u_time", run_time)
			omat.set_shader_parameter("u_reduce", vreduce)
		if _geyser_life[i] <= 0.0:
			_geyser_grounds[i].visible = false
			_geyser_overlays[i].visible = false


func _step_sparks(dt: float) -> void:
	for i: int in SPARK_CAP:
		if _spark_life[i] <= 0.0:
			_sparks[i].visible = false
			continue
		_spark_life[i] -= dt
		_sparks[i].modulate.a = clampf(_spark_life[i] / 0.18, 0.0, 1.0)


func _sync_music(app: Node) -> void:
	var bus := get_node_or_null("/root/GameAudio")
	if bus == null or app.world == null:
		return
	if app.overlay_mode != _last_overlay:
		_last_overlay = app.overlay_mode
		if app.overlay_mode == &"menu":
			bus.play_menu()
			return
	if app.world.boss_spawned != _last_boss:
		_last_boss = app.world.boss_spawned
		if app.world.boss_spawned:
			bus.play_boss(String(SimLoop.current_stage(app.world).get("boss", "")))
			return
	if app.world.stage_index != _last_stage:
		_last_stage = app.world.stage_index
		_last_boss = app.world.boss_spawned
		bus.play_stage(String(SimLoop.current_stage(app.world).get("id", "")))


func _stage_shader_style(stage_id: String, biome: String) -> float:
	if stage_id == "aether-vault":
		return 3.0
	if stage_id == "putrid-conservatory":
		return 2.0
	if biome == "rime":
		return 1.0
	return 0.0


func _biome_circle_palette(theme: String) -> Dictionary:
	match theme:
		"rime":
			return {
				"crust": Color("122030"),
				"deep": Color("254b73"),
				"mid": Color("4d9be6"),
				"hot": Color("8fd3ff"),
				"core": Color("e6f7ff"),
			}
		"glacial":
			return {
				"crust": Color("0d1829"),
				"deep": Color("1e3a5f"),
				"mid": Color("3882b8"),
				"hot": Color("6ee2ff"),
				"core": Color("dcf8ff"),
			}
		"foundry":
			return {
				"crust": Color("261b14"),
				"deep": Color("7a4822"),
				"mid": Color("d98a2b"),
				"hot": Color("f7c548"),
				"core": Color("fff2a6"),
			}
		"putrid":
			return {
				"crust": Color("112418"),
				"deep": Color("245932"),
				"mid": Color("4cb852"),
				"hot": Color("8ce665"),
				"core": Color("d8ff9e"),
			}
		"aether":
			return {
				"crust": Color("1c142e"),
				"deep": Color("4c3180"),
				"mid": Color("8a63d2"),
				"hot": Color("c29eff"),
				"core": Color("f0e4ff"),
			}
		"prima":
			return {
				"crust": Color("2b1612"),
				"deep": Color("993d1f"),
				"mid": Color("e87a24"),
				"hot": Color("ffb833"),
				"core": Color("fff3b0"),
			}
		_:
			return {
				"crust": Color("2e1815"),
				"deep": Color("9e2835"),
				"mid": Color("ea4f36"),
				"hot": Color("f79617"),
				"core": Color("f9c22b"),
			}


func _slot_mat(
	store: Array[Dictionary],
	slot: int,
	key: String,
	shader_path: String,
	use_lut: bool,
) -> ShaderMaterial:
	var d: Dictionary = store[slot]
	if d.has(key):
		return d[key] as ShaderMaterial
	var mat: ShaderMaterial = _mat_lut(shader_path) if use_lut else _mat(shader_path)
	d[key] = mat
	return mat


func _fx_texture(id: String) -> Texture2D:
	return _cached_tex("res://assets/sprites/fx/%s.png" % id)


func _cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		var loaded: Variant = load(path)
		if loaded is Texture2D:
			tex = loaded as Texture2D
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path) or FileAccess.file_exists(abs_path):
			var img: Image = Image.load_from_file(abs_path)
			if img == null or img.is_empty():
				img = Image.load_from_file(path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	_tex_cache[path] = tex
	return tex


func _load_pickup_tex(rel_path: String, fallback_size: int, fallback_color: Color) -> Texture2D:
	var tex: Texture2D = _cached_tex("res://assets/sprites/generated/%s" % rel_path)
	if tex != null:
		return tex
	return UiAtlas.generated_tex(rel_path, fallback_size, fallback_color)


func _apply_pillar_origin(spr: Sprite2D, radius: float, frame_h: float) -> void:
	var th: float = maxf(1.0, frame_h)
	if th <= radius * 2.0:
		spr.offset = Vector2.ZERO
		return
	var origin_y: float = (th - radius) / th
	spr.offset = Vector2(0.0, (0.5 - origin_y) * th)


func _fit_sprite(spr: Sprite2D, world_w: float, world_h: float) -> void:
	if spr.texture == null:
		return
	var tw: float = maxf(1.0, float(spr.texture.get_width()))
	var th: float = maxf(1.0, float(spr.texture.get_height()))
	spr.scale = Vector2(world_w / tw, world_h / th)


func _ensure_debug_actions() -> void:
	if not OS.is_debug_build():
		return
	if not InputMap.has_action("debug_spawn_gems"):
		InputMap.add_action("debug_spawn_gems")
	if not InputMap.has_action("debug_force_levelup"):
		InputMap.add_action("debug_force_levelup")


func _debug_editor_cheats(app: Node) -> void:
	if not OS.is_debug_build() or app.world == null:
		return
	if Input.is_action_just_pressed("debug_spawn_gems"):
		app.world.player.iframe_remain = 30.0
		var px: float = app.world.player.x
		var py: float = app.world.player.y
		for n: int in 8:
			var ang: float = TAU * float(n) / 8.0
			app.world.gems.spawn_gem(px + cos(ang) * 160.0, py + sin(ang) * 160.0, 8.0)
	if Input.is_action_just_pressed("debug_force_levelup"):
		app.world.player.iframe_remain = 30.0
		if app.overlay_mode == &"pause":
			app.resume_run()
		SimLevel.grant_xp(app.world, app.world.xp_need)


func _mat(path: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(path)
	return mat


func _mat_lut(path: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(path)
	if _lut_tex == null:
		_lut_tex = UiAtlas.lut_tex()
	if _lut_tex != null:
		mat.set_shader_parameter("u_lut_tex", _lut_tex)
		mat.set_shader_parameter("u_use_lut", 1.0)
	return mat


func _placeholder(color: Color, size: int) -> Texture2D:
	var img := Image.create(maxi(1, size), maxi(1, size), false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)


func _radial(color: Color, size: int) -> Texture2D:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c: Vector2 = Vector2(float(size) * 0.5, float(size) * 0.5)
	for y: int in size:
		for x: int in size:
			var d: float = Vector2(float(x), float(y)).distance_to(c) / c.x
			var a: float = clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(color.r, color.g, color.b, color.a * a * a))
	return ImageTexture.create_from_image(img)


func _make_pickup_spark_texture() -> Texture2D:
	var img := Image.create(7, 7, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var bright := Color(1.0, 1.0, 1.0, 1.0)
	var mid := Color(1.0, 1.0, 1.0, 0.72)
	for o: int in range(-2, 3):
		img.set_pixel(3 + o, 3, bright if abs(o) <= 1 else mid)
		img.set_pixel(3, 3 + o, bright if abs(o) <= 1 else mid)
	img.set_pixel(2, 2, mid)
	img.set_pixel(4, 2, mid)
	img.set_pixel(2, 4, mid)
	img.set_pixel(4, 4, mid)
	return ImageTexture.create_from_image(img)


func _make_prism_texture() -> Texture2D:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx: float = 16.0
	var cy: float = 16.0
	for y: int in 32:
		for x: int in 32:
			var dx: float = absf(float(x) + 0.5 - cx)
			var dy: float = absf(float(y) + 0.5 - cy)
			var d: float = dx / 10.0 + dy / 14.0
			if d <= 1.05 and d > 0.85:
				img.set_pixel(x, y, Color("1a1026"))
			elif d <= 0.85:
				var c: Color = Color("f0e8ff") if (float(x) < cx and float(y) < cy and d < 0.55) else (Color("a884f3") if float(x) < cx else Color("5ad4ff"))
				img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _sync_lightning_telegraphs(world: SimWorld, reduce_vfx: bool) -> void:
	var cfg: Dictionary = DictUtil.d(world.catalog.loop, "chainLightning")
	var windup_dur: float = maxf(float(cfg.get("windupDuration", 0.85)), 0.001)
	var strike_r: float = float(cfg.get("strikeRadius", 36.0))
	var quad_px: float = strike_r * 2.0
	var active: Array[int] = []
	for i: int in world.enemies.cap:
		if world.enemies.alive[i] != 0 and world.enemies.role[i] == EnemyPool.ROLE_ELITE and world.enemies.affix[i] == "chain_lightning" and world.enemies.chain_cd[i] < 0.0:
			active.append(i)
	while _lightning_tele_sprites.size() < active.size():
		var spr := Sprite2D.new()
		spr.texture = _placeholder(Color.WHITE, 64)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 2
		var mat: ShaderMaterial = _mat_lut("res://assets/shaders/lightning_telegraph.gdshader")
		spr.material = mat
		world_root.add_child(spr)
		_lightning_tele_sprites.append(spr)
		_lightning_tele_mats.append(mat)
	for k: int in active.size():
		var idx: int = active[k]
		var spr: Sprite2D = _lightning_tele_sprites[k]
		var mat: ShaderMaterial = _lightning_tele_mats[k]
		spr.visible = true
		spr.position = Vector2(world.enemies.aim_x[idx], world.enemies.aim_y[idx])
		spr.scale = Vector2(quad_px / 64.0, quad_px / 64.0)
		var prog: float = 1.0 - clampf(-world.enemies.chain_cd[idx] / windup_dur, 0.0, 1.0)
		if mat != null:
			mat.set_shader_parameter("u_progress", prog)
			mat.set_shader_parameter("u_time", world.run_time)
			mat.set_shader_parameter("u_quad_px", Vector2(quad_px, quad_px))
			mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
	for k: int in range(active.size(), _lightning_tele_sprites.size()):
		_lightning_tele_sprites[k].visible = false


func _sync_lightning_bolts(world: SimWorld, reduce_vfx: bool) -> void:
	var arcs: Array[Dictionary] = world.lightning_arcs
	while _lightning_bolt_sprites.size() < arcs.size():
		var spr := Sprite2D.new()
		spr.texture = _placeholder(Color.WHITE, 64)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 9
		var mat: ShaderMaterial = _mat_lut("res://assets/shaders/lightning_bolt.gdshader")
		spr.material = mat
		world_root.add_child(spr)
		_lightning_bolt_sprites.append(spr)
		_lightning_bolt_mats.append(mat)
	for i: int in arcs.size():
		var arc: Dictionary = arcs[i]
		var p0 := Vector2(float(arc.get("x1", 0.0)), float(arc.get("y1", 0.0)))
		var p1 := Vector2(float(arc.get("x2", 0.0)), float(arc.get("y2", 0.0)))
		var diff: Vector2 = p1 - p0
		var dist: float = maxf(8.0, diff.length())
		var spr: Sprite2D = _lightning_bolt_sprites[i]
		var mat: ShaderMaterial = _lightning_bolt_mats[i]
		spr.visible = true
		spr.position = (p0 + p1) * 0.5
		spr.rotation = atan2(diff.y, diff.x)
		spr.scale = Vector2(dist / 64.0, 24.0 / 64.0)
		var dur: float = maxf(0.001, float(arc.get("duration", 0.18)))
		var prog: float = 1.0 - clampf(float(arc.get("remain", 0.0)) / dur, 0.0, 1.0)
		var tint_i: int = int(arc.get("color", 0x77FFFF))
		var col := Color(float((tint_i >> 16) & 0xFF) / 255.0, float((tint_i >> 8) & 0xFF) / 255.0, float(tint_i & 0xFF) / 255.0)
		if mat != null:
			mat.set_shader_parameter("u_progress", prog)
			mat.set_shader_parameter("u_seed", float(i + 1) * 3.17 + p0.x * 0.01)
			mat.set_shader_parameter("u_quad_px", Vector2(dist, 24.0))
			mat.set_shader_parameter("u_color", Vector3(col.r, col.g, col.b))
			mat.set_shader_parameter("u_reduce", 1.0 if reduce_vfx else 0.0)
	for i: int in range(arcs.size(), _lightning_bolt_sprites.size()):
		_lightning_bolt_sprites[i].visible = false


func _spawn_lightning_impact(px: float, py: float) -> void:
	while _lightning_impact_sprites.size() < 12:
		var spr := Sprite2D.new()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 9
		spr.visible = false
		world_root.add_child(spr)
		_lightning_impact_sprites.append(spr)
		_lightning_impact_life.append(0.0)
	for i: int in _lightning_impact_sprites.size():
		if _lightning_impact_life[i] <= 0.0:
			_lightning_impact_life[i] = 0.24
			_lightning_impact_sprites[i].position = Vector2(px, py)
			_lightning_impact_sprites[i].texture = UiAtlas.generated_frame("vfx/lightning-impact.png", 32, 32, 0, Color("77ffff"))
			_lightning_impact_sprites[i].visible = true
			return


func _step_lightning_impacts(dt: float) -> void:
	for i: int in _lightning_impact_sprites.size():
		if _lightning_impact_life[i] <= 0.0:
			_lightning_impact_sprites[i].visible = false
			continue
		_lightning_impact_life[i] = maxf(0.0, _lightning_impact_life[i] - dt)
		var prog: float = 1.0 - clampf(_lightning_impact_life[i] / 0.24, 0.0, 1.0)
		var frame_idx: int = clampi(int(floor(prog * 4.0)), 0, 3)
		_lightning_impact_sprites[i].texture = UiAtlas.generated_frame("vfx/lightning-impact.png", 32, 32, frame_idx, Color("77ffff"))
		if _lightning_impact_life[i] <= 0.0:
			_lightning_impact_sprites[i].visible = false


func _sync_relic_pickups(world: SimWorld) -> void:
	var pickups: Array[Dictionary] = world.relic_pickups
	while _relic_caskets.size() < pickups.size():
		var casket := Sprite2D.new()
		casket.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		casket.z_index = 4
		world_root.add_child(casket)
		_relic_caskets.append(casket)
		var icon := Sprite2D.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.z_index = 5
		icon.scale = Vector2(0.85, 0.85)
		world_root.add_child(icon)
		_relic_icons.append(icon)
		var lab := Label.new()
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiAtlas.apply_label(lab, UiAtlas.TYPE_MICRO, Color("f5d76e"), 10, true)
		lab.z_index = 6
		world_root.add_child(lab)
		_relic_labels.append(lab)
	var casket_frame: int = int(floor(world.run_time * 3.0)) % 2
	var bob: float = sin(world.run_time * 4.0) * 2.0
	for i: int in pickups.size():
		var p: Dictionary = pickups[i]
		var pos := Vector2(float(p.get("x", 0.0)), float(p.get("y", 0.0)))
		var item_id: String = String(p.get("item_id", "homunculus-sting"))
		var casket: Sprite2D = _relic_caskets[i]
		casket.visible = true
		casket.position = pos + Vector2(0.0, bob)
		casket.texture = UiAtlas.generated_frame("pickups/relic-pickup.png", 24, 24, casket_frame, Color("f5d76e"))
		var icon: Sprite2D = _relic_icons[i]
		icon.visible = true
		icon.position = pos + Vector2(0.0, -16.0 + bob)
		icon.texture = UiAtlas.item_tex(item_id)
		var lab: Label = _relic_labels[i]
		lab.visible = true
		lab.text = Loc.item_name(item_id)
		lab.position = pos + Vector2(-60.0, -40.0 + bob)
		lab.size = Vector2(120.0, 16.0)
	for i: int in range(pickups.size(), _relic_caskets.size()):
		_relic_caskets[i].visible = false
		_relic_icons[i].visible = false
		_relic_labels[i].visible = false
