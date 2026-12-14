extends Node2D

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")
<<<<<<< Updated upstream

@onready var world_canvas: Node2D = $WorldCanvas
@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Node2D = $Player/Sprite
<<<<<<< Updated upstream
@onready var camera: Camera2D = $Player/Camera2D

@onready var upper_door_area: Area2D = $UpperDoorArea
@onready var lower_door_area: Area2D = $LowerDoorArea
@onready var upper_marker: Label = $UpperMarker
@onready var lower_marker: Label = $LowerMarker
=======
=======
@onready var woods_tex: Texture2D = preload("res://assets/free_pixel_16_woods.png")
@onready var buildings_tex: Texture2D = preload("res://assets/buildings_tileset.png")

@onready var ocean_layer: TileMapLayer = $OceanLayer
@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var props_layer: TileMapLayer = $PropsLayer
@onready var buildings_layer: TileMapLayer = $BuildingsLayer

@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Node2D = $Player/Sprite
>>>>>>> Stashed changes

@onready var corp_door_area: Area2D = $CorpDoorArea
@onready var suburb_door_area: Area2D = $SuburbDoorArea
@onready var mud_door_area: Area2D = $MudDoorArea

@onready var corp_marker: Label = $CorpMarker
@onready var suburb_marker: Label = $SuburbMarker
@onready var mud_marker: Label = $MudMarker
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes

@onready var hud_banner: PanelContainer = $HUD/TopBanner
@onready var dest_label: Label = $HUD/TopBanner/HBox/DestLabel
@onready var hint_label: Label = $HUD/TopBanner/HBox/HintLabel
@onready var toast_label: Label = $HUD/ToastLabel

<<<<<<< Updated upstream
<<<<<<< Updated upstream
const MOVE_SPEED: float = 210.0
const HIGH_PAY_THRESHOLD: float = 75000.0

var current_job: Job
var target_is_upper: bool = true
=======
const MOVE_SPEED: float = 220.0

var current_job: Job
var target_district: String = "corporate"
>>>>>>> Stashed changes
=======
const TILE_SIZE: int = 16
const MOVE_SPEED: float = 120.0

# Island & Bridge tile rectangles (x_min..x_max, y_min..y_max inclusive)
const CORP_ISLAND := Rect2i(2, -18, 19, 14)     # x: 2..20, y: -18..-5
const SUBURB_ISLAND := Rect2i(-9, -2, 24, 9)    # x: -9..14, y: -2..6
const RURAL_ISLAND := Rect2i(-20, 10, 19, 13)   # x: -20..-2, y: 10..22
const STONE_BRIDGE := Rect2i(10, -4, 3, 2)      # x: 10..12, y: -4..-3
const WOOD_BRIDGE := Rect2i(-9, 7, 3, 3)        # x: -9..-7, y: 7..9

var current_job: Job
var target_district: String = "corporate"
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
<<<<<<< Updated upstream
		current_job = Job.create_job("Administrative Assistant", 82000.0, "Standard Corp")

	target_is_upper = current_job.sallary >= HIGH_PAY_THRESHOLD
=======
		current_job = Job.create_job("Software Engineer", 95000.0, "Nike")

	target_district = Globals.get_job_district(current_job)
>>>>>>> Stashed changes

	_style_hud()
	_setup_markers()

	world_canvas.draw.connect(_draw_world)
	player_sprite.draw.connect(_draw_player)
<<<<<<< Updated upstream
	upper_door_area.body_entered.connect(_on_upper_door_entered)
	lower_door_area.body_entered.connect(_on_lower_door_entered)
=======
	corp_door_area.body_entered.connect(func(b): _on_door_entered(b, "corporate"))
	suburb_door_area.body_entered.connect(func(b): _on_door_entered(b, "suburban"))
	mud_door_area.body_entered.connect(func(b): _on_door_entered(b, "rural"))
>>>>>>> Stashed changes

	world_canvas.queue_redraw()
	player_sprite.queue_redraw()


func _style_hud() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.95, 0.92, 0.85, 0.96)
<<<<<<< Updated upstream
	panel_style.border_color = Color(0.24, 0.20, 0.16)
=======
	panel_style.border_color = Color(0.20, 0.16, 0.12)
>>>>>>> Stashed changes
=======
		current_job = Job.create_job("Software Engineer", 95000.0, "Nike")

	target_district = Globals.get_job_district(current_job)

	_build_tilesets_and_map()
	_style_hud()
	_setup_markers()

	player_sprite.draw.connect(_draw_player)
	corp_door_area.body_entered.connect(func(b): _on_door_entered(b, "corporate"))
	suburb_door_area.body_entered.connect(func(b): _on_door_entered(b, "suburban"))
	mud_door_area.body_entered.connect(func(b): _on_door_entered(b, "rural"))

	player_sprite.queue_redraw()


func _build_tilesets_and_map() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 1)

	# Source 0: free_pixel_16_woods.png (22x12)
	var woods_src := TileSetAtlasSource.new()
	woods_src.texture = woods_tex
	woods_src.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	ts.add_source(woods_src, 0)

	for r in range(12):
		for c in range(22):
			woods_src.create_tile(Vector2i(c, r))

	# Add solid 16x16 collision to water tile (13, 6) so player cannot walk on water
	var water_td := woods_src.get_tile_data(Vector2i(13, 6), 0)
	water_td.add_collision_polygon(0)
	water_td.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
	]))

	# Source 1: buildings_tileset.png (16x8)
	var bld_src := TileSetAtlasSource.new()
	bld_src.texture = buildings_tex
	bld_src.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	ts.add_source(bld_src, 1)

	for r in range(8):
		for c in range(16):
			bld_src.create_tile(Vector2i(c, r))

	# Add solid collision to building roofs/upper walls
	for c in range(0, 14):
		for r in range(0, 3):
			var btd := bld_src.get_tile_data(Vector2i(c, r), 0)
			btd.add_collision_polygon(0)
			btd.set_collision_polygon_points(0, 0, PackedVector2Array([
				Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
			]))

	for layer in [ocean_layer, ground_layer, props_layer, buildings_layer]:
		layer.tile_set = ts

	# Paint Ocean Water (with collision) & Islands (grass + cliff/shore edges)
	for y in range(-26, 30):
		for x in range(-28, 28):
			var pos := Vector2i(x, y)
			var in_corp := CORP_ISLAND.has_point(pos)
			var in_suburb := SUBURB_ISLAND.has_point(pos)
			var in_rural := RURAL_ISLAND.has_point(pos)
			var on_bridge := STONE_BRIDGE.has_point(pos) or WOOD_BRIDGE.has_point(pos)

			if in_corp or in_suburb or in_rural:
				var rect := CORP_ISLAND if in_corp else (SUBURB_ISLAND if in_suburb else RURAL_ISLAND)
				var tile := _pick_island_tile(pos, rect)
				ground_layer.set_cell(pos, 0, tile)
			elif on_bridge:
				ground_layer.set_cell(pos, 0, Vector2i(10, 6))
			else:
				ocean_layer.set_cell(pos, 0, Vector2i(13, 6))

	# Paint Bridges
	for y in range(STONE_BRIDGE.position.y, STONE_BRIDGE.end.y):
		for bx in range(3):
			props_layer.set_cell(Vector2i(STONE_BRIDGE.position.x + bx, y), 1, Vector2i(bx, 6 + (y % 2)))

	for y in range(WOOD_BRIDGE.position.y, WOOD_BRIDGE.end.y):
		for bx in range(3):
			props_layer.set_cell(Vector2i(WOOD_BRIDGE.position.x + bx, y), 1, Vector2i(4 + bx, 6 + (y % 2)))

	# Paint Paths
	for x in range(5, 19):
		for y in range(-11, -8):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(3, 6))
	for y in range(-9, -4):
		for x in range(10, 13):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(3, 6))

	for x in range(-1, 13):
		props_layer.set_cell(Vector2i(x, 3), 1, Vector2i(3, 6))
		props_layer.set_cell(Vector2i(x, 4), 1, Vector2i(3, 6))
	for y in range(-2, 4):
		for x in range(10, 13):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(3, 6))
	for x in range(-9, 0):
		props_layer.set_cell(Vector2i(x, 3), 1, Vector2i(7, 6))
		props_layer.set_cell(Vector2i(x, 4), 1, Vector2i(7, 6))
	for y in range(4, 7):
		for x in range(-9, -6):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(7, 6))

	for y in range(10, 18):
		for x in range(-9, -6):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(7, 6))
	for x in range(-18, -6):
		props_layer.set_cell(Vector2i(x, 17), 1, Vector2i(7, 6))
		props_layer.set_cell(Vector2i(x, 18), 1, Vector2i(7, 6))

	# --- PLACE BUILDINGS AS TILEMAPS ---
	# 1. BEST ISLAND (Top-Right): ONLY Corporate Buildings
	_place_tile_stamp(buildings_layer, Vector2i(9, -16), 1, Vector2i(0, 0), Vector2i(6, 5))
	_place_tile_stamp(buildings_layer, Vector2i(4, -15), 1, Vector2i(6, 0), Vector2i(4, 4))
	_place_tile_stamp(buildings_layer, Vector2i(16, -15), 1, Vector2i(6, 0), Vector2i(4, 4))

	# 2. MIDDLE ISLAND (Mixed): Smaller Corporate + Couple of Mud Huts
	_place_tile_stamp(buildings_layer, Vector2i(-2, -1), 1, Vector2i(6, 0), Vector2i(4, 4))
	_place_tile_stamp(buildings_layer, Vector2i(4, -1), 1, Vector2i(6, 0), Vector2i(4, 4))
	_place_tile_stamp(buildings_layer, Vector2i(-8, -1), 1, Vector2i(10, 0), Vector2i(4, 4))
	_place_tile_stamp(buildings_layer, Vector2i(10, -1), 1, Vector2i(10, 0), Vector2i(4, 4))

	# 3. LOWER ISLAND (Bottom-Left): ONLY Mud Huts
	_place_tile_stamp(buildings_layer, Vector2i(-13, 13), 1, Vector2i(10, 0), Vector2i(4, 4))
	_place_tile_stamp(buildings_layer, Vector2i(-19, 14), 1, Vector2i(10, 0), Vector2i(4, 4))
	_place_tile_stamp(buildings_layer, Vector2i(-6, 14), 1, Vector2i(10, 0), Vector2i(4, 4))

	# --- PLACE TREES, FLOWERS, ROCKS FROM free_pixel_16_woods.png ---
	_place_tile_stamp(props_layer, Vector2i(3, -8), 0, Vector2i(17, 6), Vector2i(2, 2))
	_place_tile_stamp(props_layer, Vector2i(17, -8), 0, Vector2i(17, 6), Vector2i(2, 2))
	props_layer.set_cell(Vector2i(6, -7), 0, Vector2i(16, 3))
	props_layer.set_cell(Vector2i(15, -7), 0, Vector2i(16, 3))

	_place_tile_stamp(props_layer, Vector2i(-6, 4), 0, Vector2i(17, 6), Vector2i(2, 2))
	props_layer.set_cell(Vector2i(3, 5), 0, Vector2i(5, 5))
	props_layer.set_cell(Vector2i(8, 5), 0, Vector2i(6, 5))

	_place_tile_stamp(props_layer, Vector2i(-18, 19), 0, Vector2i(19, 6), Vector2i(2, 2))
	_place_tile_stamp(props_layer, Vector2i(-15, 19), 0, Vector2i(19, 6), Vector2i(2, 2))
	_place_tile_stamp(props_layer, Vector2i(-5, 19), 0, Vector2i(17, 6), Vector2i(2, 2))
	props_layer.set_cell(Vector2i(-11, 20), 0, Vector2i(14, 2))
	props_layer.set_cell(Vector2i(-16, 12), 0, Vector2i(14, 3))

	props_layer.set_cell(Vector2i(-3, -10), 0, Vector2i(15, 6))
	props_layer.set_cell(Vector2i(16, 2), 0, Vector2i(15, 8))
	props_layer.set_cell(Vector2i(-14, 5), 0, Vector2i(14, 8))


func _pick_island_tile(pos: Vector2i, rect: Rect2i) -> Vector2i:
	var left := pos.x == rect.position.x
	var right := pos.x == rect.end.x - 1
	var top := pos.y == rect.position.y
	var bottom := pos.y == rect.end.y - 1

	if top and left:
		return Vector2i(10, 6)
	if top and right:
		return Vector2i(12, 6)
	if bottom and left:
		return Vector2i(10, 10)
	if bottom and right:
		return Vector2i(12, 10)
	if top:
		return Vector2i(11, 6)
	if bottom:
		return Vector2i(11, 10)
	if left:
		return Vector2i(9, 8)
	if right:
		return Vector2i(13, 8)
	return Vector2i(3, 3)


func _place_tile_stamp(layer: TileMapLayer, top_left_map: Vector2i, source_id: int, atlas_origin: Vector2i, size_tiles: Vector2i) -> void:
	for dy in range(size_tiles.y):
		for dx in range(size_tiles.x):
			layer.set_cell(top_left_map + Vector2i(dx, dy), source_id, atlas_origin + Vector2i(dx, dy))


func _style_hud() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.95, 0.92, 0.85, 0.96)
	panel_style.border_color = Color(0.20, 0.16, 0.12)
>>>>>>> Stashed changes
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 8
	hud_banner.add_theme_stylebox_override("panel", panel_style)

<<<<<<< Updated upstream
<<<<<<< Updated upstream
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

=======
	for lbl in [dest_label, hint_label, toast_label, corp_marker, suburb_marker, mud_marker]:
		lbl.add_theme_font_override("font", font)

	dest_label.text = "Walk to your interview: %s (%s)" % [
		String(current_job.company),
		current_job.title
	]
	dest_label.add_theme_color_override("font_color", Color(0.16, 0.14, 0.12))
	hint_label.text = "WASD / Arrows or Click to Walk"
	hint_label.add_theme_color_override("font_color", Color(0.40, 0.34, 0.26))
>>>>>>> Stashed changes
=======
	for lbl in [dest_label, hint_label, toast_label, corp_marker, suburb_marker, mud_marker]:
		lbl.add_theme_font_override("font", font)

	dest_label.text = "Walk across the bridges to your interview"
	dest_label.add_theme_color_override("font_color", Color(0.16, 0.14, 0.12))
	hint_label.text = "WASD / Arrows or Click to Walk"
	hint_label.add_theme_color_override("font_color", Color(0.40, 0.34, 0.26))
>>>>>>> Stashed changes
	toast_label.visible = false


func _setup_markers() -> void:
<<<<<<< Updated upstream
<<<<<<< Updated upstream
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
=======
	# Only show company name or job title in the area where the current job is located
=======
>>>>>>> Stashed changes
	if target_district == "corporate":
		corp_marker.text = "Corporate\n%s Interview" % String(current_job.company)
		corp_marker.add_theme_color_override("font_color", Color(1.0, 0.94, 0.42))
	else:
		corp_marker.text = "Corporate"
		corp_marker.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))

	if target_district == "suburban":
		suburb_marker.text = "Suburbs\n%s" % current_job.title
		suburb_marker.add_theme_color_override("font_color", Color(1.0, 0.94, 0.42))
	else:
		suburb_marker.text = "Suburbs"
		suburb_marker.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))

	if target_district == "rural":
		mud_marker.text = "Mud Huts\n%s" % current_job.title
		mud_marker.add_theme_color_override("font_color", Color(1.0, 0.94, 0.42))
	else:
		mud_marker.text = "Mud Huts"
		mud_marker.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes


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
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	var marker_bob := sin(pulse_time * 4.0) * 4.0
	if target_is_upper:
		upper_marker.position.y = -215.0 + marker_bob
	else:
		lower_marker.position.y = 245.0 + marker_bob
=======
	var bob := sin(pulse_time * 4.0) * 3.5
	if target_district == "corporate":
		corp_marker.position.y = -320.0 + bob
	elif target_district == "suburban":
		suburb_marker.position.y = -48.0 + bob
	else:
		mud_marker.position.y = 148.0 + bob
>>>>>>> Stashed changes
=======
	var bob := sin(pulse_time * 4.0) * 2.5
	if target_district == "corporate":
		corp_marker.position.y = -288.0 + bob
	elif target_district == "suburban":
		suburb_marker.position.y = -48.0 + bob
	else:
		mud_marker.position.y = 176.0 + bob
>>>>>>> Stashed changes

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
<<<<<<< Updated upstream
		if diff.length() < 8.0:
=======
		if diff.length() < 5.0:
>>>>>>> Stashed changes
			has_click_target = false
			player.velocity = Vector2.ZERO
		else:
			facing_dir = diff.normalized()
			player.velocity = facing_dir * MOVE_SPEED
	else:
		player.velocity = Vector2.ZERO

	player.move_and_slide()

<<<<<<< Updated upstream
<<<<<<< Updated upstream
	# Clamp inside map bounds
	player.global_position.x = clampf(player.global_position.x, -420.0, 420.0)
	player.global_position.y = clampf(player.global_position.y, -420.0, 460.0)
=======
	player.global_position.x = clampf(player.global_position.x, -480.0, 480.0)
	player.global_position.y = clampf(player.global_position.y, -440.0, 410.0)
>>>>>>> Stashed changes

	if player.velocity.length() > 10.0:
=======
	if player.velocity.length() > 8.0:
>>>>>>> Stashed changes
		walk_bob += delta * 12.0
	else:
		walk_bob = 0.0
	player_sprite.queue_redraw()


<<<<<<< Updated upstream
<<<<<<< Updated upstream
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
=======
=======
>>>>>>> Stashed changes
func _on_door_entered(body: Node2D, district: String) -> void:
	if body != player or transitioning:
		return
	if district == target_district:
		transitioning = true
		player.velocity = Vector2.ZERO
		get_tree().change_scene_to_file("res://scenes/interview.tscn")
	else:
		var dest_name := "Corporate"
		if target_district == "suburban":
			dest_name = "Suburbs"
		elif target_district == "rural":
			dest_name = "Mud Huts"
		_show_toast("Your interview is at %s!" % dest_name)
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes


func _show_toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.visible = true
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	await get_tree().create_timer(2.5).timeout
=======
	await get_tree().create_timer(2.2).timeout
>>>>>>> Stashed changes
=======
	await get_tree().create_timer(2.2).timeout
>>>>>>> Stashed changes
	if is_instance_valid(toast_label):
		toast_label.visible = false


<<<<<<< Updated upstream
<<<<<<< Updated upstream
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
=======
# --- Pixel-Art RPG Overworld Map Drawing ---

func _draw_world() -> void:
	# Ocean Water Background
	world_canvas.draw_rect(Rect2(-680, -580, 1360, 1160), Color(0.11, 0.48, 0.88))
	# Subtle water wave highlights
	for wy in range(-500, 500, 70):
		for wx in range(-580, 580, 110):
			world_canvas.draw_rect(Rect2(wx + ((wy / 70) % 2) * 35, wy, 22, 4), Color(0.28, 0.64, 0.96, 0.55))

	# Small decorative rocky islet in ocean
	_draw_island_base(Rect2(-410, 85, 42, 34))

	# 1. CORPORATE ISLAND (Top-Right, Highly Urbanized)
	var corp_rect := Rect2(20, -455, 440, 290)
	_draw_island_base(corp_rect)
	# Cobbled stone plaza & road
	_draw_stone_path(Rect2(140, -345, 220, 180))
	_draw_stone_path(Rect2(210, -170, 60, 45))

	# Manicured trees & streetlamps
	for tx in [65, 110, 390, 425]:
		_draw_pixel_tree(Vector2(tx, -380), true)
		_draw_pixel_tree(Vector2(tx, -240), true)
	_draw_flowers(Vector2(70, -290))
	_draw_flowers(Vector2(400, -310))

	# Grand Corporate Building (Castle/Tower style with crisp pixel outline)
	_draw_corporate_building(Vector2(245, -365))

	# 2. SUBURBAN ISLAND (Middle, Mixed Suburban)
	var suburb_rect := Rect2(-220, -85, 520, 210)
	_draw_island_base(suburb_rect)
	# Mix of stone path to bridge & dirt path to wooden bridge
	_draw_stone_path(Rect2(190, -85, 90, 110))
	_draw_stone_path(Rect2(-10, -25, 230, 50))
	_draw_dirt_path(Rect2(-220, 5, 210, 46))

	# Suburban houses, flowers, and trees
	_draw_suburban_house(Vector2(-10, -40), Color(0.76, 0.30, 0.28))
	_draw_suburban_house(Vector2(-145, -35), Color(0.28, 0.48, 0.72))
	_draw_pixel_tree(Vector2(130, -45), false)
	_draw_pixel_tree(Vector2(245, 65), false)
	_draw_pixel_tree(Vector2(-180, 75), false)
	_draw_flowers(Vector2(80, 55))
	_draw_flowers(Vector2(-75, 65))
	_draw_rock(Vector2(150, 75))

	# 3. TRADITIONAL / RURAL ISLAND (Bottom-Left, Mud Huts)
	var rural_rect := Rect2(-465, 125, 420, 290)
	_draw_island_base(rural_rect)
	# Winding dirt paths
	_draw_dirt_path(Rect2(-190, 125, 56, 130))
	_draw_dirt_path(Rect2(-285, 225, 150, 52))

	# Pine/forest clusters, rocks, and mud huts
	for tx in [-420, -380, -400]:
		_draw_pine_tree(Vector2(tx, 180))
		_draw_pine_tree(Vector2(tx + 12, 340))
	_draw_pixel_tree(Vector2(-105, 320), false)
	_draw_rock(Vector2(-120, 185))
	_draw_rock(Vector2(-355, 355))
	_draw_flowers(Vector2(-310, 180))

	# Mud Huts cluster (main target hut + neighboring huts)
	_draw_mud_hut(Vector2(-265, 235), 1.0)
	_draw_mud_hut(Vector2(-385, 270), 0.78)
	_draw_mud_hut(Vector2(-155, 330), 0.78)

	# 4. BRIDGES (drawn over water between islands)
	# Stone bridge: Suburban <-> Corporate
	_draw_stone_bridge(Rect2(212, -172, 56, 94))
	# Wooden bridge: Suburban <-> Mud Huts
	_draw_wooden_bridge(Rect2(-240, 10, 72, 120))


func _draw_island_base(r: Rect2) -> void:
	# White shoreline foam
	world_canvas.draw_rect(Rect2(r.position.x - 8, r.position.y - 8, r.size.x + 16, r.size.y + 18), Color(0.62, 0.88, 1.0))
	# Brown earth cliff bottom edge
	world_canvas.draw_rect(Rect2(r.position.x - 2, r.position.y + 6, r.size.x + 4, r.size.y + 6), Color(0.54, 0.32, 0.20))
	world_canvas.draw_rect(Rect2(r.position.x - 2, r.position.y + 6, r.size.x + 4, r.size.y + 6), Color(0.14, 0.12, 0.10), false, 2.0)
	# Lush bright green grass top
	world_canvas.draw_rect(r, Color(0.52, 0.80, 0.24))
	world_canvas.draw_rect(r, Color(0.14, 0.16, 0.10), false, 2.0)


func _draw_stone_path(r: Rect2) -> void:
	world_canvas.draw_rect(r, Color(0.82, 0.80, 0.74))
	world_canvas.draw_rect(r, Color(0.58, 0.56, 0.50), false, 2.0)


func _draw_dirt_path(r: Rect2) -> void:
	world_canvas.draw_rect(r, Color(0.76, 0.58, 0.40))
	world_canvas.draw_rect(r, Color(0.56, 0.40, 0.24), false, 2.0)


func _draw_stone_bridge(r: Rect2) -> void:
	world_canvas.draw_rect(r, Color(0.78, 0.76, 0.72))
	world_canvas.draw_rect(Rect2(r.position.x, r.position.y, 7, r.size.y), Color(0.52, 0.52, 0.54))
	world_canvas.draw_rect(Rect2(r.end.x - 7, r.position.y, 7, r.size.y), Color(0.52, 0.52, 0.54))
	for y in range(int(r.position.y) + 12, int(r.end.y), 14):
		world_canvas.draw_line(Vector2(r.position.x + 7, y), Vector2(r.end.x - 7, y), Color(0.58, 0.56, 0.52), 2.0)
	world_canvas.draw_rect(r, Color(0.16, 0.16, 0.18), false, 2.0)


func _draw_wooden_bridge(r: Rect2) -> void:
	world_canvas.draw_rect(r, Color(0.62, 0.40, 0.22))
	world_canvas.draw_rect(Rect2(r.position.x, r.position.y, 6, r.size.y), Color(0.42, 0.26, 0.14))
	world_canvas.draw_rect(Rect2(r.end.x - 6, r.position.y, 6, r.size.y), Color(0.42, 0.26, 0.14))
	for y in range(int(r.position.y) + 10, int(r.end.y), 12):
		world_canvas.draw_line(Vector2(r.position.x + 6, y), Vector2(r.end.x - 6, y), Color(0.36, 0.22, 0.12), 2.0)
	world_canvas.draw_rect(r, Color(0.16, 0.12, 0.08), false, 2.0)


func _draw_pixel_tree(pos: Vector2, manicured: bool) -> void:
	world_canvas.draw_rect(Rect2(pos.x - 5, pos.y + 8, 10, 14), Color(0.46, 0.28, 0.16))
	world_canvas.draw_rect(Rect2(pos.x - 5, pos.y + 8, 10, 14), Color(0.14, 0.12, 0.10), false, 1.5)
	var col := Color(0.22, 0.64, 0.28) if not manicured else Color(0.26, 0.72, 0.34)
	world_canvas.draw_circle(pos, 18, col)
	world_canvas.draw_circle(pos + Vector2(-4, -5), 11, col.lightened(0.22))
	world_canvas.draw_arc(pos, 18, 0, TAU, 16, Color(0.12, 0.20, 0.10), 2.0)


func _draw_pine_tree(pos: Vector2) -> void:
	world_canvas.draw_rect(Rect2(pos.x - 4, pos.y + 10, 8, 12), Color(0.42, 0.26, 0.14))
	var pts := PackedVector2Array([
		Vector2(pos.x, pos.y - 24),
		Vector2(pos.x + 16, pos.y + 12),
		Vector2(pos.x - 16, pos.y + 12)
	])
	world_canvas.draw_colored_polygon(pts, Color(0.16, 0.48, 0.22))
	world_canvas.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.10, 0.18, 0.10), 2.0)


func _draw_flowers(pos: Vector2) -> void:
	world_canvas.draw_circle(pos, 4, Color(0.95, 0.35, 0.25))
	world_canvas.draw_circle(pos + Vector2(12, 6), 4, Color(0.75, 0.32, 0.90))
	world_canvas.draw_circle(pos + Vector2(-6, 10), 3.5, Color(0.98, 0.85, 0.25))


func _draw_rock(pos: Vector2) -> void:
	world_canvas.draw_rect(Rect2(pos.x - 10, pos.y - 6, 20, 14), Color(0.58, 0.56, 0.54))
	world_canvas.draw_rect(Rect2(pos.x - 10, pos.y - 6, 20, 14), Color(0.18, 0.16, 0.16), false, 2.0)


func _draw_corporate_building(center: Vector2) -> void:
	# Grand pixel castle/corporate tower
	var r := Rect2(center.x - 75, center.y - 55, 150, 110)
	world_canvas.draw_rect(Rect2(r.position.x + 6, r.position.y + 6, r.size.x, r.size.y), Color(0.10, 0.14, 0.12, 0.32))
	world_canvas.draw_rect(r, Color(0.74, 0.78, 0.84))
	world_canvas.draw_rect(Rect2(r.position.x, r.position.y - 12, r.size.x, 18), Color(0.78, 0.24, 0.24))
	world_canvas.draw_rect(Rect2(r.position.x, r.position.y - 12, r.size.x, 18), Color(0.14, 0.14, 0.16), false, 2.0)
	world_canvas.draw_rect(r, Color(0.14, 0.14, 0.16), false, 2.5)
	for wy in range(int(r.position.y) + 16, int(r.end.y) - 36, 26):
		for wx in range(int(r.position.x) + 16, int(r.end.x) - 20, 32):
			world_canvas.draw_rect(Rect2(wx, wy, 20, 16), Color(0.45, 0.78, 0.96))
			world_canvas.draw_rect(Rect2(wx, wy, 20, 16), Color(0.14, 0.18, 0.24), false, 1.5)
	# Double door
	world_canvas.draw_rect(Rect2(center.x - 18, r.end.y - 34, 36, 34), Color(0.28, 0.56, 0.78))
	world_canvas.draw_rect(Rect2(center.x - 18, r.end.y - 34, 36, 34), Color(0.14, 0.14, 0.16), false, 2.0)


func _draw_suburban_house(center: Vector2, roof_color: Color) -> void:
	var r := Rect2(center.x - 36, center.y - 20, 72, 48)
	world_canvas.draw_rect(r, Color(0.92, 0.88, 0.78))
	world_canvas.draw_rect(r, Color(0.18, 0.16, 0.14), false, 2.0)
	var roof := PackedVector2Array([
		Vector2(center.x - 42, center.y - 18),
		Vector2(center.x, center.y - 46),
		Vector2(center.x + 42, center.y - 18)
	])
	world_canvas.draw_colored_polygon(roof, roof_color)
	world_canvas.draw_polyline(roof + PackedVector2Array([roof[0]]), Color(0.16, 0.14, 0.14), 2.0)
	world_canvas.draw_rect(Rect2(center.x - 9, r.end.y - 22, 18, 22), Color(0.36, 0.22, 0.14))
	world_canvas.draw_rect(Rect2(center.x - 28, center.y - 6, 12, 12), Color(0.55, 0.82, 0.96))


func _draw_mud_hut(center: Vector2, s: float) -> void:
	var w := 88.0 * s
	var h := 58.0 * s
	world_canvas.draw_rect(Rect2(center.x - w * 0.5, center.y - h * 0.3, w, h), Color(0.68, 0.46, 0.30))
	world_canvas.draw_rect(Rect2(center.x - w * 0.5, center.y - h * 0.3, w, h), Color(0.18, 0.12, 0.08), false, 2.0)
	var roof := PackedVector2Array([
		Vector2(center.x - w * 0.60, center.y - h * 0.24),
		Vector2(center.x, center.y - h * 0.98),
		Vector2(center.x + w * 0.60, center.y - h * 0.24)
	])
	world_canvas.draw_colored_polygon(roof, Color(0.80, 0.65, 0.30))
	world_canvas.draw_polyline(roof + PackedVector2Array([roof[0]]), Color(0.20, 0.16, 0.08), 2.0)
	var dw := 22.0 * s
	var dh := 30.0 * s
	world_canvas.draw_rect(Rect2(center.x - dw * 0.5, center.y + h * 0.7 - dh, dw, dh), Color(0.22, 0.14, 0.08))
>>>>>>> Stashed changes


func _draw_player() -> void:
	var bob := sin(walk_bob) * 2.5 if absf(walk_bob) > 0.01 else 0.0
<<<<<<< Updated upstream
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
=======
	player_sprite.draw_circle(Vector2(0, 14), 11, Color(0, 0, 0, 0.28))
	var leg_offset := sin(walk_bob) * 4.0 if absf(walk_bob) > 0.01 else 0.0
	player_sprite.draw_rect(Rect2(-8, 4 + leg_offset, 6, 10), Color(0.18, 0.20, 0.28))
	player_sprite.draw_rect(Rect2(2, 4 - leg_offset, 6, 10), Color(0.18, 0.20, 0.28))
	player_sprite.draw_rect(Rect2(-11, -12 + bob, 22, 18), Color(0.86, 0.32, 0.24))
	player_sprite.draw_rect(Rect2(-11, -12 + bob, 22, 18), Color(0.14, 0.12, 0.10), false, 1.5)
	player_sprite.draw_rect(Rect2(-9, -28 + bob, 18, 16), Color(0.45, 0.28, 0.18))
	player_sprite.draw_rect(Rect2(-9, -31 + bob, 18, 6), Color(0.08, 0.08, 0.09))
>>>>>>> Stashed changes
	var ex := clampf(facing_dir.x * 3.0, -3.0, 3.0)
	player_sprite.draw_rect(Rect2(-5 + ex, -22 + bob, 3, 3), Color(0.08, 0.08, 0.09))
	player_sprite.draw_rect(Rect2(2 + ex, -22 + bob, 3, 3), Color(0.08, 0.08, 0.09))
=======
func _draw_player() -> void:
	var bob := sin(walk_bob) * 1.2 if absf(walk_bob) > 0.01 else 0.0
	player_sprite.draw_circle(Vector2(0, 6), 5.5, Color(0, 0, 0, 0.28))
	var leg_offset := sin(walk_bob) * 2.0 if absf(walk_bob) > 0.01 else 0.0
	player_sprite.draw_rect(Rect2(-4, 2 + leg_offset, 3, 4), Color(0.18, 0.20, 0.28))
	player_sprite.draw_rect(Rect2(1, 2 - leg_offset, 3, 4), Color(0.18, 0.20, 0.28))
	player_sprite.draw_rect(Rect2(-5, -6 + bob, 10, 8), Color(0.86, 0.32, 0.24))
	player_sprite.draw_rect(Rect2(-5, -6 + bob, 10, 8), Color(0.14, 0.12, 0.10), false, 1.0)
	player_sprite.draw_rect(Rect2(-4, -14 + bob, 8, 8), Color(0.45, 0.28, 0.18))
	player_sprite.draw_rect(Rect2(-4, -15 + bob, 8, 3), Color(0.08, 0.08, 0.09))
	var ex := clampf(facing_dir.x * 1.5, -1.5, 1.5)
	player_sprite.draw_rect(Rect2(-2.5 + ex, -11 + bob, 1.5, 1.5), Color(0.08, 0.08, 0.09))
	player_sprite.draw_rect(Rect2(1 + ex, -11 + bob, 1.5, 1.5), Color(0.08, 0.08, 0.09))
>>>>>>> Stashed changes
