class_name LevelUpView
extends Control

signal choice_picked(index: int)

const CARD_SIZE: Vector2 = Vector2(273, 390)
const CARD_TILT: Array[float] = [-4.5, 0.0, 4.5]
const HOLD_DURATION: float = 1.0
const RARITY_TEXT: Dictionary = {
	"common": Color("d4b484"),
	"uncommon": Color("88c0d0"),
	"rare": Color("d4b46a"),
	"lunar": Color("62e0ff"),
}

var _banner: PanelContainer
var _title: Label
var _row: HBoxContainer
var _hold_hint: Label
var _meta_bar: HBoxContainer
var _reroll_btn: Button
var _cards: Array[Button] = []
var _hold_tracks: Array[ColorRect] = []
var _hold_bars: Array[ColorRect] = []
var _built: bool = false
var _offer_key: String = ""
var _world: SimWorld
var _holding_index: int = -1
var _holding_source: StringName = &""
var _hold_elapsed: float = 0.0


func _ready() -> void:
	_build()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		_cancel_hold()


func _process(delta: float) -> void:
	if not visible or _holding_index < 0 or _holding_index >= _cards.size():
		return
	var still_held: bool = false
	if _holding_source == &"mouse":
		still_held = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	elif _holding_source == &"confirm":
		still_held = Input.is_action_pressed("confirm")
	if not still_held:
		_cancel_hold()
		return
	_hold_elapsed += delta
	var ratio: float = clampf(_hold_elapsed / HOLD_DURATION, 0.0, 1.0)
	_update_hold_visual(_holding_index, ratio)
	if _hold_elapsed >= HOLD_DURATION:
		var picked: int = _holding_index
		_cancel_hold()
		choice_picked.emit(picked)


func begin_confirm_hold() -> void:
	if not visible or _cards.is_empty():
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	var idx: int = _cards.find(focused as Button)
	if idx < 0:
		idx = 0
	_begin_hold(idx, &"confirm")


static func compute_offer_key(world: SimWorld) -> String:
	if world == null:
		return ""
	var key: String = "%d|%d|%d|%s|" % [world.rerolls_left, world.banishes_left, world.locks_left, world.locked_item_id]
	for item: Dictionary in world.offer:
		key += String(item.get("id", "")) + "|"
	return key


func refresh(world: SimWorld) -> void:
	if not _built:
		_build()
	visible = true
	_world = world
	if world == null:
		return
	var key: String = compute_offer_key(world)
	if key == _offer_key and _cards.size() == world.offer.size():
		_refresh_meta_bar(world)
		_focus_first()
		return
	_offer_key = key
	_rebuild_cards(world)


func reroll(world: SimWorld = null) -> bool:
	var target: SimWorld = world if world != null else _world
	if target == null:
		return false
	if not SimLevel.reroll_choices(target):
		_play_ui("error")
		return false
	_play_ui("reroll")
	refresh(target)
	return true


func focus_primary() -> void:
	_focus_first()


func _build() -> void:
	if _built:
		return
	_built = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var stage := CenterContainer.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(col)
	var header := CenterContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(header)
	_banner = PanelContainer.new()
	_banner.name = "TitleBanner"
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_banner.custom_minimum_size = Vector2(0, 63)
	# Caps are 94px; keep copy in the stretchable middle only.
	_banner.add_theme_stylebox_override("panel", UiAtlas.nine_slice("sting-banner", "idle", Vector4(100, 12, 100, 20)))
	header.add_child(_banner)
	_title = Label.new()
	_title.text = tr("ui.levelup.title")
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiAtlas.apply_label(_title, UiAtlas.TYPE_DISPLAY, UiAtlas.GOLD_MOLTEN, 28, true)
	_banner.add_child(_title)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 28)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_row)
	_hold_hint = Label.new()
	_hold_hint.name = "HoldHint"
	_hold_hint.text = tr("ui.levelup.hold_hint")
	_hold_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hold_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiAtlas.apply_label(_hold_hint, UiAtlas.TYPE_META, UiAtlas.ASH, 14, true)
	col.add_child(_hold_hint)
	_meta_bar = HBoxContainer.new()
	_meta_bar.name = "MetaActionBar"
	_meta_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_meta_bar.add_theme_constant_override("separation", 16)
	_meta_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_meta_bar)
	_reroll_btn = Button.new()
	_reroll_btn.name = "RerollBtn"
	_reroll_btn.custom_minimum_size = Vector2(220, 44)
	_reroll_btn.text = "%s [R]" % tr("ui.levelup.reroll").replace("{n}", "0")
	_style_meta_btn(_reroll_btn, Color("2e2018"), UiAtlas.GOLD_MOLTEN)
	_reroll_btn.pressed.connect(func() -> void: reroll(_world))
	_meta_bar.add_child(_reroll_btn)


func _rebuild_cards(world: SimWorld) -> void:
	_cancel_hold()
	for child: Node in _row.get_children():
		_row.remove_child(child)
		child.queue_free()
	_cards.clear()
	_hold_tracks.clear()
	_hold_bars.clear()
	for i: int in world.offer.size():
		var item: Dictionary = world.offer[i]
		var id: String = String(item.get("id", ""))
		var is_locked: bool = (id != "" and world.locked_item_id == id)
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 10)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var card := _make_card(item, i, is_locked)
		col.add_child(card)
		var actions := HBoxContainer.new()
		actions.alignment = BoxContainer.ALIGNMENT_CENTER
		actions.add_theme_constant_override("separation", 8)
		var lock_btn := Button.new()
		lock_btn.name = "LockBtn_%d" % i
		lock_btn.custom_minimum_size = Vector2(124, 34)
		lock_btn.text = tr("ui.levelup.locked") if is_locked else tr("ui.levelup.lock").replace("{n}", str(world.locks_left))
		lock_btn.disabled = (not is_locked) and (world.locks_left <= 0 and world.locked_item_id == "")
		_style_meta_btn(
			lock_btn,
			Color("1c2a34") if is_locked else Color("1d1822"),
			Color("62e0ff") if is_locked else UiAtlas.BRASS
		)
		var captured_lock_i: int = i
		lock_btn.pressed.connect(func() -> void: _on_lock_pressed(captured_lock_i))
		actions.add_child(lock_btn)

		var banish_btn := Button.new()
		banish_btn.name = "BanishBtn_%d" % i
		banish_btn.custom_minimum_size = Vector2(124, 34)
		banish_btn.text = tr("ui.levelup.banish").replace("{n}", str(world.banishes_left))
		banish_btn.disabled = world.banishes_left <= 0
		_style_meta_btn(banish_btn, Color("2c171b"), Color("b84444"))
		var captured_banish_i: int = i
		banish_btn.pressed.connect(func() -> void: _on_banish_pressed(captured_banish_i))
		actions.add_child(banish_btn)

		col.add_child(actions)
		_row.add_child(col)
		_cards.append(card)
	_refresh_meta_bar(world)
	_focus_first()


func _make_card(item: Dictionary, index: int, is_locked: bool = false) -> Button:
	var id: String = String(item.get("id", ""))
	var rarity: String = String(item.get("rarity", "common"))
	var btn := Button.new()
	btn.custom_minimum_size = CARD_SIZE
	btn.clip_contents = true
	btn.offset_transform_enabled = true
	btn.pivot_offset = CARD_SIZE * 0.5
	var tilt: float = CARD_TILT[index] if index < CARD_TILT.size() else 0.0
	btn.offset_transform_rotation = deg_to_rad(tilt)
	btn.flat = true
	btn.mouse_entered.connect(func() -> void: _play_ui("hover"))
	var empty := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("focus", UiAtlas.empty_focus())
	btn.add_theme_stylebox_override("disabled", empty)
	var card_art := TextureRect.new()
	card_art.texture = UiAtlas.frame("card-%s" % rarity)
	card_art.stretch_mode = TextureRect.STRETCH_SCALE
	card_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(card_art)
	var inner := VBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 22.0
	inner.offset_right = -22.0
	inner.offset_top = 20.0
	inner.offset_bottom = -18.0
	inner.add_theme_constant_override("separation", 6)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(inner)
	var name_box := PanelContainer.new()
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_box.add_theme_stylebox_override("panel", _card_inset(Color(10.0 / 255.0, 8.0 / 255.0, 14.0 / 255.0, 0.78), Color(196.0 / 255.0, 163.0 / 255.0, 90.0 / 255.0, 0.28), Vector4(10, 4, 10, 4)))
	inner.add_child(name_box)
	var name_lab := Label.new()
	name_lab.text = Loc.item_name(id)
	name_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lab.custom_minimum_size = Vector2(0, 32)
	name_lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiAtlas.apply_label(name_lab, UiAtlas.TYPE_DISPLAY, UiAtlas.PARCHMENT, 17, true)
	name_box.add_child(name_lab)
	var art := TextureRect.new()
	art.texture = UiAtlas.item_tex(id)
	art.custom_minimum_size = Vector2(96, 96)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(art)
	var rarity_lab := Label.new()
	rarity_lab.text = tr("ui.levelup.rarity.%s" % rarity)
	rarity_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rarity_color: Color = RARITY_TEXT.get(rarity, UiAtlas.PARCHMENT)
	UiAtlas.apply_label(rarity_lab, UiAtlas.TYPE_META, rarity_color, 14, true)
	inner.add_child(rarity_lab)
	var desc_box := PanelContainer.new()
	desc_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_box.add_theme_stylebox_override("panel", _card_inset(Color(10.0 / 255.0, 8.0 / 255.0, 14.0 / 255.0, 0.68), Color(196.0 / 255.0, 163.0 / 255.0, 90.0 / 255.0, 0.22), Vector4(10, 8, 10, 8)))
	inner.add_child(desc_box)
	var desc := VBoxContainer.new()
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.add_theme_constant_override("separation", 6)
	desc.alignment = BoxContainer.ALIGNMENT_CENTER
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_box.add_child(desc)
	var hooks: Variant = item.get("hooks", [])
	if typeof(hooks) == TYPE_ARRAY:
		for hook_v: Variant in hooks:
			var formatted: Dictionary = ArchivesContent._format_hook(hook_v)
			var hook_lab := Label.new()
			hook_lab.text = String(formatted.get("text", ""))
			hook_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hook_lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var hook_color: Color = Color("7dff9a") if bool(formatted.get("up", true)) else Color("ff7a6e")
			UiAtlas.apply_label(hook_lab, UiAtlas.TYPE_META, hook_color, 15, true)
			desc.add_child(hook_lab)
	var divider := ColorRect.new()
	divider.color = Color(196.0 / 255.0, 163.0 / 255.0, 90.0 / 255.0, 0.28)
	divider.custom_minimum_size = Vector2(0, 1)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc.add_child(divider)
	var lore := Label.new()
	lore.text = Loc.item_lore(id)
	lore.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lore.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiAtlas.apply_label(lore, UiAtlas.TYPE_MICRO, UiAtlas.ASH, 13)
	desc.add_child(lore)
	var hold_track := ColorRect.new()
	hold_track.name = "HoldTrack"
	hold_track.color = Color(0.05, 0.04, 0.07, 0.88)
	hold_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_track.anchor_left = 0.0
	hold_track.anchor_right = 1.0
	hold_track.anchor_top = 1.0
	hold_track.anchor_bottom = 1.0
	hold_track.offset_left = 18.0
	hold_track.offset_right = -18.0
	hold_track.offset_top = -14.0
	hold_track.offset_bottom = -6.0
	hold_track.visible = false
	btn.add_child(hold_track)
	var hold_fill := ColorRect.new()
	hold_fill.name = "HoldFill"
	hold_fill.color = UiAtlas.GOLD_MOLTEN
	hold_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_fill.anchor_left = 0.0
	hold_fill.anchor_right = 0.0
	hold_fill.anchor_top = 0.0
	hold_fill.anchor_bottom = 1.0
	hold_track.add_child(hold_fill)
	_hold_tracks.append(hold_track)
	_hold_bars.append(hold_fill)
	btn.button_down.connect(func() -> void: _begin_hold(index, &"mouse"))
	btn.button_up.connect(func() -> void: _cancel_hold())
	btn.mouse_entered.connect(func() -> void:
		btn.offset_transform_rotation = 0.0
		btn.offset_transform_scale = Vector2(1.03, 1.03)
	)
	btn.mouse_exited.connect(func() -> void:
		if _holding_index == index and _holding_source == &"mouse":
			_cancel_hold()
		btn.offset_transform_rotation = deg_to_rad(tilt)
		btn.offset_transform_scale = Vector2.ONE
	)
	if is_locked:
		var lock_badge := PanelContainer.new()
		lock_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock_badge.add_theme_stylebox_override("panel", _card_inset(Color("10222ce6"), Color("62e0ff"), Vector4(8, 2, 8, 2)))
		lock_badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		lock_badge.offset_left = -92.0
		lock_badge.offset_right = -14.0
		lock_badge.offset_top = 8.0
		lock_badge.offset_bottom = 30.0
		var lock_lab := Label.new()
		lock_lab.text = tr("ui.levelup.locked")
		lock_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiAtlas.apply_label(lock_lab, UiAtlas.TYPE_MICRO, Color("62e0ff"), 10, true)
		lock_badge.add_child(lock_lab)
		btn.add_child(lock_badge)
	return btn


func _refresh_meta_bar(world: SimWorld) -> void:
	if _reroll_btn == null or world == null:
		return
	_reroll_btn.text = "%s [R]" % tr("ui.levelup.reroll").replace("{n}", str(world.rerolls_left))
	_reroll_btn.disabled = world.rerolls_left <= 0


func _on_lock_pressed(index: int) -> void:
	if _world == null:
		return
	if not SimLevel.toggle_lock_choice(_world, index):
		_play_ui("error")
		return
	_play_ui("lock")
	refresh(_world)


func _on_banish_pressed(index: int) -> void:
	if _world == null:
		return
	if not SimLevel.banish_choice(_world, index):
		_play_ui("error")
		return
	_play_ui("banish")
	refresh(_world)


func _style_meta_btn(btn: Button, bg: Color, border: Color) -> void:
	var normal := _card_inset(bg, border, Vector4(12, 6, 12, 6))
	var hover := _card_inset(bg.lightened(0.14), UiAtlas.BRASS_BRIGHT, Vector4(12, 6, 12, 6))
	var disabled := _card_inset(Color("141116"), Color("3a333e"), Vector4(12, 6, 12, 6))
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_stylebox_override("focus", UiAtlas.empty_focus())
	if UiAtlas.body_font() != null:
		btn.add_theme_font_override("font", UiAtlas.body_font())
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", UiAtlas.PARCHMENT)
	btn.add_theme_color_override("font_hover_color", UiAtlas.GOLD_MOLTEN)
	btn.add_theme_color_override("font_disabled_color", UiAtlas.ASH)


func _card_inset(fill: Color, border: Color, pad: Vector4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = pad.x
	sb.content_margin_top = pad.y
	sb.content_margin_right = pad.z
	sb.content_margin_bottom = pad.w
	return sb


func _focus_first() -> void:
	if _cards.is_empty():
		return
	_cards[0].grab_focus()


func _play_ui(kind: String) -> void:
	var bus: Node = get_node_or_null("/root/GameAudio")
	if bus != null:
		bus.play_ui(kind)


func _begin_hold(index: int, source: StringName) -> void:
	if index < 0 or index >= _cards.size():
		return
	if _holding_index == index and _holding_source == source:
		return
	_cancel_hold()
	_holding_index = index
	_holding_source = source
	_hold_elapsed = 0.0
	_update_hold_visual(index, 0.0)


func _cancel_hold() -> void:
	var prev: int = _holding_index
	_holding_index = -1
	_holding_source = &""
	_hold_elapsed = 0.0
	if prev >= 0 and prev < _hold_tracks.size():
		_hold_tracks[prev].visible = false
	if prev >= 0 and prev < _hold_bars.size():
		_hold_bars[prev].anchor_right = 0.0
	if prev >= 0 and prev < _cards.size():
		var card: Button = _cards[prev]
		var tilt: float = CARD_TILT[prev] if prev < CARD_TILT.size() else 0.0
		if card.is_hovered():
			card.offset_transform_rotation = 0.0
			card.offset_transform_scale = Vector2(1.03, 1.03)
		else:
			card.offset_transform_rotation = deg_to_rad(tilt)
			card.offset_transform_scale = Vector2.ONE


func _update_hold_visual(index: int, ratio: float) -> void:
	if index < 0 or index >= _cards.size():
		return
	if index < _hold_tracks.size():
		_hold_tracks[index].visible = true
	if index < _hold_bars.size():
		_hold_bars[index].anchor_right = clampf(ratio, 0.0, 1.0)
	var card: Button = _cards[index]
	card.offset_transform_rotation = 0.0
	var s: float = 1.03 + 0.03 * clampf(ratio, 0.0, 1.0)
	card.offset_transform_scale = Vector2(s, s)
