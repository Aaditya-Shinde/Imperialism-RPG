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
@onready var toast_label: Label = get_node_or_null("HUD/ToastLabel")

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

	if Globals.has_method("get_job_district"):
		target_district = Globals.get_job_district(current_job)
	else:
		target_district = "corporate" if current_job.sallary >= 80000.0 else ("suburban" if current_job.sallary >= 45000.0 else "rural")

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

	# Paint Buildings aligned with CorpDoorArea (192, -172), SuburbDoorArea (0, 52), MudDoorArea (-176, 276)
	# Corporate Office (tiles x: 10..13, y: -15..-12 -> door at x: 11..12, y: -11)
	for dy in range(4):
		for dx in range(4):
			buildings_layer.set_cell(Vector2i(10 + dx, -15 + dy), 1, Vector2i(dx, dy))

	# Suburban Office (tiles x: -2..1, y: -1..2 -> door at x: -1..0, y: 3)
	for dy in range(4):
		for dx in range(4):
			buildings_layer.set_cell(Vector2i(-2 + dx, -1 + dy), 1, Vector2i(5 + dx, dy))

	# Rural / Mud Hut Office (tiles x: -13..-10, y: 13..16 -> door at x: -12..-11, y: 17)
	for dy in range(4):
		for dx in range(4):
			buildings_layer.set_cell(Vector2i(-13 + dx, 13 + dy), 1, Vector2i(10 + dx, dy))


func _pick_island_tile(pos: Vector2i, rect: Rect2i) -> Vector2i:
	var left := pos.x == rect.position.x
	var right := pos.x == rect.end.x - 1
	var top := pos.y == rect.position.y
	var bottom := pos.y == rect.end.y - 1

	if top and left:
		return Vector2i(1, 1)
	if top and right:
		return Vector2i(3, 1)
	if bottom and left:
		return Vector2i(1, 3)
	if bottom and right:
		return Vector2i(3, 3)
	if top:
		return Vector2i(2, 1)
	if bottom:
		return Vector2i(2, 3)
	if left:
		return Vector2i(1, 2)
	if right:
		return Vector2i(3, 2)
	return Vector2i(2, 2)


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
		walk_bob += delta * 14.0
	elif has_click_target:
		var to_target := click_target - player.global_position
		if to_target.length() <= 4.0:
			has_click_target = false
			player.velocity = Vector2.ZERO
			walk_bob = 0.0
		else:
			facing_dir = to_target.normalized()
			player.velocity = facing_dir * MOVE_SPEED
			walk_bob += delta * 14.0
	else:
		player.velocity = Vector2.ZERO
		walk_bob = 0.0

	player.move_and_slide()
	if player.get_slide_collision_count() > 0 and has_click_target and player.velocity.length() < 5.0:
		has_click_target = false

	player_sprite.queue_redraw()


func _draw_player() -> void:
	var bob_y := sin(walk_bob) * 1.5 if player.velocity.length() > 1.0 else 0.0
	# Shadow
	player_sprite.draw_circle(Vector2(0, 5), 4.5, Color(0, 0, 0, 0.3))
	# Body
	player_sprite.draw_rect(Rect2(-4, -4 + bob_y, 8, 8), Color(0.22, 0.48, 0.78))
	# Head
	player_sprite.draw_rect(Rect2(-3.5, -10 + bob_y, 7, 6), Color(0.55, 0.36, 0.24))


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
	get_tree().change_scene_to_file("res://scenes/interview.tscn")
