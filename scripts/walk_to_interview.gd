extends Node2D

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")

@onready var ocean_layer: TileMapLayer = get_node_or_null("OceanLayer")
@onready var ground_layer: TileMapLayer = get_node_or_null("GroundLayer")
@onready var props_layer: TileMapLayer = get_node_or_null("PropsLayer")
@onready var buildings_layer: TileMapLayer = get_node_or_null("BuildingsLayer")

@onready var player: CharacterBody2D = $Player
@onready var black_character_sprite: AnimatedSprite2D = $Player/BlackCharacterSprite
@onready var white_character_sprite: AnimatedSprite2D = $Player/WhiteCharacterSprite

@onready var corp_door_area: Area2D = $CorpDoorArea
@onready var suburb_door_area: Area2D = $SuburbDoorArea
@onready var mud_door_area: Area2D = $MudDoorArea

@onready var corp_marker: Label = $CorpMarker
@onready var suburb_marker: Label = $SuburbMarker
@onready var mud_marker: Label = $MudMarker

@onready var hud_banner: PanelContainer = $HUD/TopBanner
@onready var dest_label: Label = $HUD/TopBanner/HBox/DestLabel
@onready var hint_label: Label = $HUD/TopBanner/HBox/HintLabel
@onready var toast_label: Label = get_node_or_null("HUD/ToastLabel")

@export var black_sprite_languages: PackedStringArray = ["xhosa", "xh", "es"]
@export var force_white_for_english: bool = true

const MOVE_SPEED: float = 120.0

var current_job: Job
var target_district: String = "corporate"
var transitioning: bool = false
var facing_dir: Vector2 = Vector2.DOWN
var click_target: Vector2 = Vector2.ZERO
var has_click_target: bool = false
var pulse_time: float = 0.0
var active_sprite: AnimatedSprite2D
var _last_language_key: String = ""


func _ready() -> void:
	add_to_group("language_listeners")

	if Globals.current_interview_job != null:
		current_job = Globals.current_interview_job
	else:
		current_job = Job.create_job("Software Engineer", 95000.0, "Nike")

	if Globals.has_method("get_job_district"):
		target_district = Globals.get_job_district(current_job)
	else:
		target_district = "corporate" if current_job.sallary >= 80000.0 else ("suburban" if current_job.sallary >= 45000.0 else "rural")

	if Globals.has_signal("language_changed") and not Globals.is_connected("language_changed", _on_language_changed):
		Globals.connect("language_changed", _on_language_changed)

	_select_player_sprite(true)
	_style_hud()
	_setup_markers()

	corp_door_area.body_entered.connect(func(b): _on_door_entered(b, "corporate"))
	suburb_door_area.body_entered.connect(func(b): _on_door_entered(b, "suburban"))
	mud_door_area.body_entered.connect(func(b): _on_door_entered(b, "rural"))


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_select_player_sprite(true)


func _on_language_changed(_lang: String) -> void:
	_select_player_sprite(true)


func on_language_changed(_lang: String) -> void:
	_select_player_sprite(true)


func _get_active_language() -> String:
	if Globals != null and "selected_language" in Globals:
		var selected := String(Globals.selected_language).strip_edges().to_lower()
		if not selected.is_empty():
			return selected
	return TranslationServer.get_locale().strip_edges().to_lower()


func _is_english(lang: String) -> bool:
	return lang == "english" or lang == "en" or lang.begins_with("en_") or lang.begins_with("en-")


func _should_use_white_sprite() -> bool:
	var lang := _get_active_language()
	if force_white_for_english and _is_english(lang):
		return true

	for entry in black_sprite_languages:
		var code := entry.strip_edges().to_lower()
		if code.is_empty():
			continue
		if lang == code or lang.begins_with(code + "_") or lang.begins_with(code + "-"):
			return false

	if _is_english(lang):
		return true

	if Globals != null and Globals.has_method("prefers_white_sprite"):
		return bool(Globals.prefers_white_sprite(current_job))

	return true


func _select_player_sprite(force_update: bool = false) -> void:
	var current_lang := _get_active_language()
	var show_white := _should_use_white_sprite()
	var desired_sprite := white_character_sprite if show_white else black_character_sprite

	if not force_update and active_sprite == desired_sprite and current_lang == _last_language_key:
		white_character_sprite.visible = show_white
		black_character_sprite.visible = not show_white
		return

	_last_language_key = current_lang
	var prev_sprite := active_sprite

	white_character_sprite.visible = show_white
	black_character_sprite.visible = not show_white
	if show_white:
		black_character_sprite.stop()
	else:
		white_character_sprite.stop()

	active_sprite = desired_sprite

	if prev_sprite != null and prev_sprite != active_sprite and active_sprite != null:
		active_sprite.flip_h = prev_sprite.flip_h
		if active_sprite.sprite_frames != null and active_sprite.sprite_frames.has_animation(prev_sprite.animation):
			var frame_count := active_sprite.sprite_frames.get_frame_count(prev_sprite.animation)
			var synced_frame := mini(prev_sprite.frame, max(0, frame_count - 1))
			active_sprite.play(prev_sprite.animation)
			active_sprite.frame = synced_frame
			active_sprite.frame_progress = prev_sprite.frame_progress

	_update_animation(player.velocity if player else Vector2.ZERO)


func _style_hud() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.95, 0.92, 0.85, 0.96)
	panel_style.border_color = Color(0.20, 0.16, 0.12)
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 8
	hud_banner.add_theme_stylebox_override("panel", panel_style)

	for lbl in [dest_label, hint_label]:
		if lbl:
			lbl.add_theme_font_override("font", font)
			lbl.add_theme_color_override("font_color", Color(0.18, 0.15, 0.12))

	for marker in [corp_marker, suburb_marker, mud_marker]:
		if marker:
			marker.add_theme_font_override("font", font)

	var district_names := {
		"corporate": "Corporate",
		"suburban": "Suburbs",
		"rural": "Mud Huts"
	}
	var target_name: String = district_names.get(target_district, "Corporate")
	dest_label.text = "Interview at %s — Walk to %s!" % [String(current_job.company), target_name]


func _setup_markers() -> void:
	corp_marker.text = "Corporate" + (" ★" if target_district == "corporate" else "")
	suburb_marker.text = "Suburbs" + (" ★" if target_district == "suburban" else "")
	mud_marker.text = "Mud Huts" + (" ★" if target_district == "rural" else "")

	corp_marker.modulate = Color(1.0, 0.92, 0.45) if target_district == "corporate" else Color(1, 1, 1, 0.85)
	suburb_marker.modulate = Color(1.0, 0.92, 0.45) if target_district == "suburban" else Color(1, 1, 1, 0.85)
	mud_marker.modulate = Color(1.0, 0.92, 0.45) if target_district == "rural" else Color(1, 1, 1, 0.85)


func _unhandled_input(event: InputEvent) -> void:
	if transitioning:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		click_target = get_global_mouse_position()
		has_click_target = true


func _physics_process(delta: float) -> void:
	if transitioning:
		return

	_select_player_sprite(false)

	pulse_time += delta
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if dir == Vector2.ZERO:
		var wasd := Vector2(
			Input.get_action_strength("d") - Input.get_action_strength("a") if InputMap.has_action("d") and InputMap.has_action("a") else 0.0,
			Input.get_action_strength("s") - Input.get_action_strength("w") if InputMap.has_action("s") and InputMap.has_action("w") else 0.0
		)
		if wasd == Vector2.ZERO:
			wasd = Vector2(
				(1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0),
				(1.0 if Input.is_key_pressed(KEY_S) else 0.0) - (1.0 if Input.is_key_pressed(KEY_W) else 0.0)
			)
		dir = wasd.normalized()

	if dir != Vector2.ZERO:
		has_click_target = false
		facing_dir = dir
		player.velocity = dir * MOVE_SPEED
	elif has_click_target:
		var to_target := click_target - player.global_position
		if to_target.length() <= 4.0:
			has_click_target = false
			player.velocity = Vector2.ZERO
		else:
			facing_dir = to_target.normalized()
			player.velocity = facing_dir * MOVE_SPEED
	else:
		player.velocity = Vector2.ZERO

	player.move_and_slide()
	if player.get_slide_collision_count() > 0 and has_click_target and player.velocity.length() < 5.0:
		has_click_target = false

	_update_animation(player.velocity)


func _update_animation(vel: Vector2) -> void:
	if active_sprite == null or active_sprite.sprite_frames == null:
		return

	if absf(facing_dir.x) > 0.15:
		active_sprite.flip_h = facing_dir.x < 0.0

	var moving := vel.length() > 1.0
	var anim_name := "walk_down" if moving else "idle_down"

	if absf(facing_dir.y) >= absf(facing_dir.x):
		if facing_dir.y < -0.15:
			anim_name = "walk_up" if moving else "idle_up"
		else:
			anim_name = "walk_down" if moving else "idle_down"
	else:
		anim_name = "walk_side" if moving else "idle_side"

	if active_sprite.sprite_frames.has_animation(anim_name):
		if active_sprite.animation != anim_name or not active_sprite.is_playing():
			active_sprite.play(anim_name)
	elif active_sprite.sprite_frames.has_animation("idle_down"):
		active_sprite.play("idle_down")


func _on_door_entered(body: Node2D, district: String) -> void:
	if body != player or transitioning:
		return

	if district != target_district:
		has_click_target = false
		var district_names := {"corporate": "Corporate", "suburban": "Suburbs", "rural": "Mud Huts"}
		hint_label.text = "Wrong building! Head to %s ★" % district_names.get(target_district, "Corporate")
		if toast_label:
			toast_label.text = hint_label.text
		return

	transitioning = true
	player.velocity = Vector2.ZERO
	_update_animation(Vector2.ZERO)
	get_tree().change_scene_to_file("res://scenes/interview.tscn")
