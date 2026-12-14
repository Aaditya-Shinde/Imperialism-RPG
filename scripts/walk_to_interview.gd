extends Node2D

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")

@onready var world_canvas: Node2D = $WorldCanvas
@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Node2D = $Player/Sprite
@onready var camera: Camera2D = $Player/Camera2D

@onready var upper_door_area: Area2D = $UpperDoorArea
@onready var lower_door_area: Area2D = $LowerDoorArea
@onready var upper_marker: Label = $UpperMarker
@onready var lower_marker: Label = $LowerMarker

@onready var hud_banner: PanelContainer = $HUD/TopBanner
@onready var dest_label: Label = $HUD/TopBanner/HBox/DestLabel
@onready var hint_label: Label = $HUD/TopBanner/HBox/HintLabel
@onready var toast_label: Label = $HUD/ToastLabel

const MOVE_SPEED: float = 210.0
const HIGH_PAY_THRESHOLD: float = 75000.0

var current_job: Job
var target_is_upper: bool = true
var transitioning: bool = false
var walk_bob: float = 0.0
var facing_dir: Vector2 = Vector2.DOWN
var click_target: Vector2 = Vector2.ZERO
var has_click_target: bool = false
var pulse_time: float = 0.0


func _ready() -> void:
	if Globals.current_interview_job != null:
		current_job = Globals.current_interview_job
	else:
		current_job = Job.create_job("Administrative Assistant", 82000.0, "Standard Corp")

	target_is_upper = current_job.sallary >= HIGH_PAY_THRESHOLD

	_style_hud()
	_setup_markers()

	world_canvas.draw.connect(_draw_world)
	player_sprite.draw.connect(_draw_player)
	upper_door_area.body_entered.connect(_on_upper_door_entered)
	lower_door_area.body_entered.connect(_on_lower_door_entered)

	world_canvas.queue_redraw()
	player_sprite.queue_redraw()


func _style_hud() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.95, 0.92, 0.85, 0.96)
	panel_style.border_color = Color(0.24, 0.20, 0.16)
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 8
	hud_banner.add_theme_stylebox_override("panel", panel_style)

	for lbl in [dest_label, hint_label, toast_label, upper_marker, lower_marker]:
		lbl.add_theme_font_override("font", font)

	var district := "Corporate Heights (Top)" if target_is_upper else "Lower District Mud Hut (Bottom)"
	dest_label.text = "Interview: %s (%s)  |  Walk to: %s" % [
		String(current_job.company),
		current_job.title,
		district
	]
	dest_label.add_theme_color_override("font_color", Color(0.16, 0.14, 0.12))
	hint_label.text = "WASD / Arrows or Click to Walk"
	hint_label.add_theme_color_override("font_color", Color(0.42, 0.35, 0.28))

	toast_label.visible = false


func _setup_markers() -> void:
	if target_is_upper:
		upper_marker.text = "ENTER INTERVIEW\n(" + String(current_job.company) + ")"
		upper_marker.add_theme_color_override("font_color", Color(1.0, 0.92, 0.35))
		lower_marker.text = "Lower District\n(Low-Pay Mud Hut)"
		lower_marker.add_theme_color_override("font_color", Color(0.88, 0.82, 0.72))
	else:
		upper_marker.text = "Corporate Heights\n(High-Pay Tower)"
		upper_marker.add_theme_color_override("font_color", Color(0.82, 0.90, 0.98))
		lower_marker.text = "ENTER INTERVIEW\n(" + String(current_job.company) + ")"
		lower_marker.add_theme_color_override("font_color", Color(1.0, 0.92, 0.35))


func _unhandled_input(event: InputEvent) -> void:
	if transitioning:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		click_target = get_global_mouse_position()
		has_click_target = true


func _physics_process(delta: float) -> void:
	if transitioning:
		return

	pulse_time += delta
	var marker_bob := sin(pulse_time * 4.0) * 4.0
	if target_is_upper:
		upper_marker.position.y = -215.0 + marker_bob
	else:
		lower_marker.position.y = 245.0 + marker_bob

	var input_vec := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_vec == Vector2.ZERO:
		var kx := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
		var ky := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		input_vec = Vector2(kx, ky).normalized()

	if input_vec != Vector2.ZERO:
		has_click_target = false
		facing_dir = input_vec
		player.velocity = input_vec * MOVE_SPEED
	elif has_click_target:
		var diff := click_target - player.global_position
		if diff.length() < 8.0:
			has_click_target = false
			player.velocity = Vector2.ZERO
		else:
			facing_dir = diff.normalized()
			player.velocity = facing_dir * MOVE_SPEED
	else:
		player.velocity = Vector2.ZERO

	player.move_and_slide()

	# Clamp inside map bounds
	player.global_position.x = clampf(player.global_position.x, -420.0, 420.0)
	player.global_position.y = clampf(player.global_position.y, -420.0, 460.0)

	if player.velocity.length() > 10.0:
		walk_bob += delta * 12.0
	else:
		walk_bob = 0.0
	player_sprite.queue_redraw()


func _on_upper_door_entered(body: Node2D) -> void:
	if body != player or transitioning:
		return
	if target_is_upper:
		_enter_interview()
	else:
		_show_toast("Wrong building! Your interview is at the Mud Hut at the bottom.")


func _on_lower_door_entered(body: Node2D) -> void:
	if body != player or transitioning:
		return
	if not target_is_upper:
		_enter_interview()
	else:
		_show_toast("Wrong building! Your interview is at the Corporate Tower at the top.")


func _show_toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.visible = true
	await get_tree().create_timer(2.5).timeout
	if is_instance_valid(toast_label):
		toast_label.visible = false


func _enter_interview() -> void:
	transitioning = true
	player.velocity = Vector2.ZERO
	get_tree().change_scene_to_file("res://scenes/interview.tscn")


# --- Top-Down World Drawing ---

func _draw_world() -> void:
	# 1. UPPER DISTRICT (y: -500 to -40) - Rich, manicured green & paved stone plaza
	world_canvas.draw_rect(Rect2(-520, -500, 1040, 460), Color(0.32, 0.66, 0.36)) # Lush lawn
	# Clean marble/stone plaza walkway
	world_canvas.draw_rect(Rect2(-240, -340, 480, 300), Color(0.84, 0.85, 0.88))
	world_canvas.draw_rect(Rect2(-240, -340, 480, 300), Color(0.65, 0.67, 0.72), false, 3.0)
	# Red/gold carpet leading to Corporate Tower
	world_canvas.draw_rect(Rect2(-28, -220, 56, 180), Color(0.75, 0.22, 0.22))
	world_canvas.draw_rect(Rect2(-32, -220, 4, 180), Color(0.92, 0.78, 0.28))
	world_canvas.draw_rect(Rect2(28, -220, 4, 180), Color(0.92, 0.78, 0.28))

	# Decorative manicured trees & streetlamps in upper district
	for tx in [-340, -280, 280, 340]:
		_draw_tree(Vector2(tx, -260), Color(0.18, 0.48, 0.24))
		_draw_tree(Vector2(tx, -120), Color(0.22, 0.54, 0.28))

	# Grand Corporate Tower (Top Building)
	# Shadow
	world_canvas.draw_rect(Rect2(-152, -412, 320, 190), Color(0.15, 0.22, 0.18, 0.35))
	# Main glass & marble facade
	world_canvas.draw_rect(Rect2(-160, -420, 320, 190), Color(0.24, 0.42, 0.62))
	world_canvas.draw_rect(Rect2(-160, -420, 320, 190), Color(0.88, 0.90, 0.94), false, 6.0)
	# Gold roof trim
	world_canvas.draw_rect(Rect2(-168, -430, 336, 16), Color(0.92, 0.76, 0.26))
	# Glowing office windows grid
	for wy in range(-400, -290, 34):
		for wx in range(-136, 120, 46):
			world_canvas.draw_rect(Rect2(wx, wy, 30, 22), Color(0.68, 0.88, 0.98))
			world_canvas.draw_rect(Rect2(wx, wy, 30, 22), Color(0.18, 0.30, 0.46), false, 2.0)
	# Marble pillars & grand glass double door
	world_canvas.draw_rect(Rect2(-56, -276, 16, 46), Color(0.92, 0.92, 0.94))
	world_canvas.draw_rect(Rect2(40, -276, 16, 46), Color(0.92, 0.92, 0.94))
	world_canvas.draw_rect(Rect2(-32, -276, 64, 46), Color(0.45, 0.82, 0.95))
	world_canvas.draw_rect(Rect2(-2, -276, 4, 46), Color(0.92, 0.76, 0.26))

	# 2. MIDDLE DIVIDING ROAD (y: -40 to +70)
	world_canvas.draw_rect(Rect2(-520, -40, 1040, 110), Color(0.26, 0.27, 0.30))
	world_canvas.draw_rect(Rect2(-520, -40, 1040, 6), Color(0.75, 0.75, 0.78))
	world_canvas.draw_rect(Rect2(-520, 64, 1040, 6), Color(0.62, 0.52, 0.40))
	for rx in range(-480, 480, 64):
		world_canvas.draw_rect(Rect2(rx, 12, 34, 6), Color(0.92, 0.80, 0.28))

	# 3. LOWER DISTRICT (y: +70 to +520) - Dusty earth, dry scrub, mud huts
	world_canvas.draw_rect(Rect2(-520, 70, 1040, 450), Color(0.68, 0.50, 0.34)) # Dusty red-brown earth
	# Worn dirt footpath
	world_canvas.draw_rect(Rect2(-34, 70, 68, 220), Color(0.56, 0.40, 0.27))
	# Cracked/dry patches
	for px in [-320, -180, 190, 310]:
		world_canvas.draw_rect(Rect2(px, 160, 44, 24), Color(0.58, 0.42, 0.28))
		world_canvas.draw_rect(Rect2(px + 20, 340, 36, 20), Color(0.55, 0.40, 0.26))
		_draw_scrub(Vector2(px + 10, 240))

	# Side mud hut (decoration, left)
	_draw_mud_hut(Vector2(-260, 320), 0.85)
	# Side tin shack (decoration, right)
	_draw_tin_shack(Vector2(250, 330))

	# Main Lower-District Mud Hut (Bottom Interview Building)
	_draw_mud_hut(Vector2(0, 330), 1.15)


func _draw_tree(pos: Vector2, leaf_color: Color) -> void:
	world_canvas.draw_rect(Rect2(pos.x - 6, pos.y + 8, 12, 20), Color(0.42, 0.28, 0.16))
	world_canvas.draw_circle(pos, 24, leaf_color)
	world_canvas.draw_circle(pos + Vector2(-6, -6), 14, leaf_color.lightened(0.15))


func _draw_scrub(pos: Vector2) -> void:
	world_canvas.draw_circle(pos, 10, Color(0.52, 0.48, 0.24))
	world_canvas.draw_circle(pos + Vector2(8, 3), 7, Color(0.46, 0.42, 0.20))


func _draw_mud_hut(center: Vector2, s: float) -> void:
	var w := 130.0 * s
	var h := 90.0 * s
	# Shadow
	world_canvas.draw_rect(Rect2(center.x - w * 0.5 + 8, center.y - h * 0.4 + 8, w, h), Color(0.25, 0.16, 0.10, 0.35))
	# Mud-brick walls
	world_canvas.draw_rect(Rect2(center.x - w * 0.5, center.y - h * 0.4, w, h), Color(0.62, 0.43, 0.28))
	world_canvas.draw_rect(Rect2(center.x - w * 0.5, center.y - h * 0.4, w, h), Color(0.38, 0.25, 0.16), false, 3.0)
	# Thatched straw roof (overlapping warm ochre/brown tiers)
	var roof_pts := PackedVector2Array([
		Vector2(center.x - w * 0.62, center.y - h * 0.32),
		Vector2(center.x, center.y - h * 1.05),
		Vector2(center.x + w * 0.62, center.y - h * 0.32)
	])
	world_canvas.draw_colored_polygon(roof_pts, Color(0.76, 0.62, 0.30))
	world_canvas.draw_polyline(roof_pts + PackedVector2Array([roof_pts[0]]), Color(0.44, 0.34, 0.16), 3.0)
	# Small wooden doorway
	var dw := 32.0 * s
	var dh := 44.0 * s
	world_canvas.draw_rect(Rect2(center.x - dw * 0.5, center.y + h * 0.6 - dh, dw, dh), Color(0.24, 0.15, 0.09))


func _draw_tin_shack(center: Vector2) -> void:
	world_canvas.draw_rect(Rect2(center.x - 55, center.y - 30, 110, 72), Color(0.52, 0.54, 0.56))
	world_canvas.draw_rect(Rect2(center.x - 55, center.y - 30, 110, 72), Color(0.32, 0.30, 0.28), false, 3.0)
	# Slanted corrugated roof
	world_canvas.draw_rect(Rect2(center.x - 62, center.y - 44, 124, 18), Color(0.64, 0.42, 0.30))
	world_canvas.draw_rect(Rect2(center.x - 14, center.y + 6, 28, 36), Color(0.24, 0.18, 0.14))


func _draw_player() -> void:
	var bob := sin(walk_bob) * 2.5 if absf(walk_bob) > 0.01 else 0.0
	# Shadow
	player_sprite.draw_circle(Vector2(0, 14), 12, Color(0, 0, 0, 0.28))
	# Legs
	var leg_offset := sin(walk_bob) * 4.0 if absf(walk_bob) > 0.01 else 0.0
	player_sprite.draw_rect(Rect2(-8, 4 + leg_offset, 6, 10), Color(0.18, 0.20, 0.28))
	player_sprite.draw_rect(Rect2(2, 4 - leg_offset, 6, 10), Color(0.18, 0.20, 0.28))
	# Torso
	player_sprite.draw_rect(Rect2(-11, -12 + bob, 22, 18), Color(0.22, 0.52, 0.72))
	# Head
	player_sprite.draw_rect(Rect2(-9, -28 + bob, 18, 16), Color(0.45, 0.28, 0.18))
	player_sprite.draw_rect(Rect2(-9, -31 + bob, 18, 6), Color(0.08, 0.08, 0.09))
	# Eyes
	var ex := clampf(facing_dir.x * 3.0, -3.0, 3.0)
	player_sprite.draw_rect(Rect2(-5 + ex, -22 + bob, 3, 3), Color(0.08, 0.08, 0.09))
	player_sprite.draw_rect(Rect2(2 + ex, -22 + bob, 3, 3), Color(0.08, 0.08, 0.09))
