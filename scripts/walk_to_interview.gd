extends Node2D

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")
@onready var woods_tex: Texture2D = preload("res://assets/free_pixel_16_woods.png")
@onready var buildings_tex: Texture2D = preload("res://assets/buildings_tileset.png")

@onready var ocean_layer: TileMapLayer = $OceanLayer
@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var props_layer: TileMapLayer = $PropsLayer
@onready var buildings_layer: TileMapLayer = $BuildingsLayer

@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Node2D = $Player/Sprite

@onready var corp_door_area: Area2D = $CorpDoorArea
@onready var suburb_door_area: Area2D = $SuburbDoorArea
@onready var mud_door_area: Area2D = $MudDoorArea

@onready var corp_marker: Label = $CorpMarker
@onready var suburb_marker: Label = $SuburbMarker
@onready var mud_marker: Label = $MudMarker

@onready var hud_banner: PanelContainer = $HUD/TopBanner
@onready var dest_label: Label = $HUD/TopBanner/HBox/DestLabel
@onready var hint_label: Label = $HUD/TopBanner/HBox/HintLabel
@onready var toast_label: Label = $HUD/ToastLabel

const TILE_SIZE: int = 16
const MOVE_SPEED: float = 150.0

# Expanded 3 Islands & 2 Bridges (x, y, width, height in 16x16 tiles)
const CORP_ISLAND := Rect2i(2, -26, 26, 20)     # x: 2..27, y: -26..-7
const SUBURB_ISLAND := Rect2i(-14, -3, 34, 14)   # x: -14..19, y: -3..10
const RURAL_ISLAND := Rect2i(-28, 14, 26, 18)    # x: -28..-3, y: 14..31
const STONE_BRIDGE := Rect2i(13, -6, 3, 3)       # x: 13..15, y: -6..-4
const WOOD_BRIDGE := Rect2i(-13, 11, 3, 3)       # x: -13..-11, y: 11..13

var current_job: Job
var target_district: String = "corporate"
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

	# Solid 16x16 collision on ocean water tile (13, 6)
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

	# Solid collision on building roofs/upper walls (rows 0..2), leaving bottom row open for doors/paths
	for c in range(0, 14):
		for r in range(0, 3):
			var btd := bld_src.get_tile_data(Vector2i(c, r), 0)
			btd.add_collision_polygon(0)
			btd.set_collision_polygon_points(0, 0, PackedVector2Array([
				Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
			]))

	for layer in [ocean_layer, ground_layer, props_layer, buildings_layer]:
		layer.tile_set = ts

	# Paint Ocean Water (with collision) & 3 Islands
	for y in range(-34, 39):
		for x in range(-36, 36):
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

	# Paint Bridges (using posmod so negative y indices wrap cleanly to 0 or 1!)
	for y in range(STONE_BRIDGE.position.y, STONE_BRIDGE.end.y):
		for bx in range(3):
			props_layer.set_cell(Vector2i(STONE_BRIDGE.position.x + bx, y), 1, Vector2i(bx, 6 + posmod(y, 2)))

	for y in range(WOOD_BRIDGE.position.y, WOOD_BRIDGE.end.y):
		for bx in range(3):
			props_layer.set_cell(Vector2i(WOOD_BRIDGE.position.x + bx, y), 1, Vector2i(4 + bx, 6 + posmod(y, 2)))

	# Paint Wide Unobstructed Paths
	# Corporate Island: wide stone plaza well below buildings + path to stone bridge
	for x in range(5, 25):
		for y in range(-16, -13):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(3, 6))
	for y in range(-13, -6):
		for x in range(13, 16):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(3, 6))

	# Middle Island: wide 3-tile road well below buildings + connectors to both bridges
	for x in range(-13, 17):
		for y in range(5, 8):
			var path_tile := Vector2i(3, 6) if x >= 0 else Vector2i(7, 6)
			props_layer.set_cell(Vector2i(x, y), 1, path_tile)
	for y in range(-3, 5):
		for x in range(13, 16):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(3, 6))
	for y in range(8, 11):
		for x in range(-13, -10):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(7, 6))

	# Rural Island: wide dirt paths well below mud huts + connector from wooden bridge
	for y in range(14, 26):
		for x in range(-13, -10):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(7, 6))
	for x in range(-25, -5):
		for y in range(24, 27):
			props_layer.set_cell(Vector2i(x, y), 1, Vector2i(7, 6))

	# --- PLACE BUILDINGS AS TILEMAPS ---
	# 1. BEST ISLAND (Top-Right): ONLY Corporate Buildings
	_place_tile_stamp(buildings_layer, Vector2i(12, -23), 1, Vector2i(0, 0), Vector2i(6, 5))   # Main Grand Corporate
	_place_tile_stamp(buildings_layer, Vector2i(5, -22), 1, Vector2i(6, 0), Vector2i(4, 4))    # Smaller Corporate
	_place_tile_stamp(buildings_layer, Vector2i(21, -22), 1, Vector2i(6, 0), Vector2i(4, 4))   # Smaller Corporate

	# 2. MIDDLE ISLAND (Mixed): Smaller Corporate + Couple of Mud Huts
	_place_tile_stamp(buildings_layer, Vector2i(-2, -1), 1, Vector2i(6, 0), Vector2i(4, 4))    # Main Smaller Corporate
	_place_tile_stamp(buildings_layer, Vector2i(5, -1), 1, Vector2i(6, 0), Vector2i(4, 4))     # Smaller Corporate
	_place_tile_stamp(buildings_layer, Vector2i(-10, -1), 1, Vector2i(10, 0), Vector2i(4, 4))  # Mud Hut 1
	_place_tile_stamp(buildings_layer, Vector2i(14, -1), 1, Vector2i(10, 0), Vector2i(4, 4))   # Mud Hut 2

	# 3. LOWER ISLAND (Bottom-Left): ONLY Mud Huts
	_place_tile_stamp(buildings_layer, Vector2i(-17, 18), 1, Vector2i(10, 0), Vector2i(4, 4))  # Main Mud Hut
	_place_tile_stamp(buildings_layer, Vector2i(-25, 19), 1, Vector2i(10, 0), Vector2i(4, 4))  # Mud Hut 2
	_place_tile_stamp(buildings_layer, Vector2i(-8, 19), 1, Vector2i(10, 0), Vector2i(4, 4))   # Mud Hut 3

	# --- PLACE TREES, FLOWERS, ROCKS FROM free_pixel_16_woods.png (kept off paths) ---
	_place_tile_stamp(props_layer, Vector2i(4, -11), 0, Vector2i(17, 6), Vector2i(2, 2))
	_place_tile_stamp(props_layer, Vector2i(22, -11), 0, Vector2i(17, 6), Vector2i(2, 2))
	props_layer.set_cell(Vector2i(8, -10), 0, Vector2i(16, 3))
	props_layer.set_cell(Vector2i(19, -10), 0, Vector2i(16, 3))

	_place_tile_stamp(props_layer, Vector2i(-7, 8), 0, Vector2i(17, 6), Vector2i(2, 2))
	_place_tile_stamp(props_layer, Vector2i(16, 8), 0, Vector2i(17, 6), Vector2i(2, 2))
	props_layer.set_cell(Vector2i(2, 9), 0, Vector2i(5, 5))
	props_layer.set_cell(Vector2i(9, 9), 0, Vector2i(6, 5))

	_place_tile_stamp(props_layer, Vector2i(-26, 28), 0, Vector2i(19, 6), Vector2i(2, 2))
	_place_tile_stamp(props_layer, Vector2i(-21, 28), 0, Vector2i(19, 6), Vector2i(2, 2))
	_place_tile_stamp(props_layer, Vector2i(-7, 28), 0, Vector2i(17, 6), Vector2i(2, 2))
	props_layer.set_cell(Vector2i(-15, 29), 0, Vector2i(14, 2))
	props_layer.set_cell(Vector2i(-22, 16), 0, Vector2i(14, 3))

	props_layer.set_cell(Vector2i(-3, -12), 0, Vector2i(15, 6))
	props_layer.set_cell(Vector2i(23, 2), 0, Vector2i(15, 8))
	props_layer.set_cell(Vector2i(-20, 6), 0, Vector2i(14, 8))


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
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 8
	hud_banner.add_theme_stylebox_override("panel", panel_style)

	for lbl in [dest_label, hint_label, toast_label, corp_marker, suburb_marker, mud_marker]:
		lbl.add_theme_font_override("font", font)

	dest_label.text = "Walk across the bridges to your interview"
	dest_label.add_theme_color_override("font_color", Color(0.16, 0.14, 0.12))
	hint_label.text = "WASD / Arrows or Click to Walk"
	hint_label.add_theme_color_override("font_color", Color(0.40, 0.34, 0.26))
	toast_label.visible = false


func _setup_markers() -> void:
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
	var bob := sin(pulse_time * 4.0) * 2.5
	if target_district == "corporate":
		corp_marker.position.y = -402.0 + bob
	elif target_district == "suburban":
		suburb_marker.position.y = -52.0 + bob
	else:
		mud_marker.position.y = 252.0 + bob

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
		if diff.length() < 5.0:
			has_click_target = false
			player.velocity = Vector2.ZERO
		else:
			facing_dir = diff.normalized()
			player.velocity = facing_dir * MOVE_SPEED
	else:
		player.velocity = Vector2.ZERO

	player.move_and_slide()

	if player.velocity.length() > 8.0:
		walk_bob += delta * 12.0
	else:
		walk_bob = 0.0
	player_sprite.queue_redraw()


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


func _show_toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.visible = true
	await get_tree().create_timer(2.2).timeout
	if is_instance_valid(toast_label):
		toast_label.visible = false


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
