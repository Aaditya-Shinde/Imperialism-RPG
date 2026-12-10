@tool
extends Node2D

class_name Application

@export var min_size: Vector2 = Vector2(150, 100)
@export var resize_margin: float = 10.0
@export var content_scene: PackedScene
@export var fit_content_children: bool = true  # Control children of Content fill it
@export var content_scale: Vector2 = Vector2.ONE:
	set(value):
		content_scale = value
		if is_node_ready() and content:
			content.scale = content_scale
			_layout()
@export var window_size: Vector2 = Vector2(300, 200):
	set(value):
		window_size = value.max(min_size).round()
		if is_node_ready():
			_layout()

@onready var content: Control = $Content
@onready var top_bar: Control = $TopBar
@onready var top_bar_grab: CollisionShape2D = $TopBar/Area2D/CollisionShape2D
@onready var close_button: CollisionShape2D = $TopBar/Area2D2/CollisionShape2D

var _blocker: Control
var _following_mouse := false
var _mouse_offset := Vector2.ZERO

var _resize_x := 0
var _resize_y := false
var _was_pressed := false
var _drag_start_mouse := Vector2.ZERO
var _drag_start_pos := Vector2.ZERO
var _drag_start_size := Vector2.ZERO

func _ready() -> void:
	content.clip_contents = true
	content.scale = content_scale

	if not Engine.is_editor_hint():
		if top_bar_grab.shape:
			top_bar_grab.shape = top_bar_grab.shape.duplicate()
		if close_button.shape:
			close_button.shape = close_button.shape.duplicate()

		# Full-size control behind everything that swallows clicks in the window
		_blocker = Control.new()
		_blocker.name = "InputBlocker"
		_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(_blocker)
		move_child(_blocker, 0)
		top_bar.mouse_filter = Control.MOUSE_FILTER_STOP
		content.mouse_filter = Control.MOUSE_FILTER_STOP

		_adopt_children()
		if content_scene:
			add_content(content_scene.instantiate())

	window_size = _size_from_nodes()
	_layout()

#NOT DONE PLEASE DO
# TODO: FINISH EVERYTHING FUCK

func set_background(color: Color):
	#content.c
	pass

func _size_from_nodes() -> Vector2:
	# Factor in the scale so the initial window size is correct if content is pre-scaled
	return Vector2(content.size.x * content_scale.x, (content.size.y * content_scale.y) + top_bar.size.y)

# The single place where every part of the window gets its size and position
func _layout() -> void:
	if content == null or top_bar == null:
		return

	var bar_h: float = top_bar.size.y
	var s := window_size

	top_bar.position = Vector2.ZERO
	top_bar.size = Vector2(s.x, bar_h)

	content.position = Vector2(0, bar_h)
	# Divide by scale so the visual footprint still perfectly fits the window boundaries
	content.size = Vector2(s.x, maxf(0.0, s.y - bar_h)) / content_scale

	if fit_content_children:
		for child in content.get_children():
			if child is Control:
				child.position = Vector2.ZERO
				child.size = content.size / child.scale

	var grab_shape := top_bar_grab.shape as RectangleShape2D
	var close_shape := close_button.shape as RectangleShape2D
	if grab_shape and close_shape:
		var close_w := close_shape.size.x
		var grab_w := maxf(0.0, s.x - close_w)
		grab_shape.size = Vector2(grab_w, bar_h)
		close_shape.size.y = bar_h
		top_bar_grab.position = Vector2(grab_w / 2.0, bar_h / 2.0)
		close_button.position = Vector2(s.x - close_w / 2.0, bar_h / 2.0)

	if _blocker:
		_blocker.position = Vector2.ZERO
		_blocker.size = s

	queue_redraw()

# Anything added directly under the window root is moved into Content
func _adopt_children() -> void:
	for child in get_children():
		if child == content or child == top_bar or child == _blocker:
			continue
		child.reparent(content, false)

# From code: window.add_content(my_node)
func add_content(node: Node, fill := true) -> Node:
	content.add_child(node)
	if fill and node is Control:
		node.position = Vector2.ZERO
		node.size = content.size / node.scale
	return node

func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(Vector2.ZERO, window_size), Color(1, 1, 1, 0.5), false, 1.0)

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		position = position.round()
		# Dragging Content's handles in the editor updates everything else
		var current := _size_from_nodes()
		if not current.is_equal_approx(window_size):
			window_size = current
		return

	var pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var mouse := get_global_mouse_position()

	if not pressed:
		_following_mouse = false
		_resize_x = 0
		_resize_y = false
	elif not _was_pressed:
		_on_press(mouse)
	_was_pressed = pressed

	if _following_mouse:
		global_position = (mouse - _mouse_offset).round()
		return

	if _resize_x != 0 or _resize_y:
		# Mouse movement converted from screen units to the window's local units
		var d := (mouse - _drag_start_mouse) / global_scale
		var new_size := _drag_start_size
		if _resize_x == 1:
			new_size.x = _drag_start_size.x + d.x
		elif _resize_x == -1:
			new_size.x = _drag_start_size.x - d.x
		if _resize_y:
			new_size.y = _drag_start_size.y + d.y

		window_size = new_size  # setter clamps, rounds and runs _layout()

		if _resize_x == -1:
			global_position.x = roundf(_drag_start_pos.x + (_drag_start_size.x - window_size.x) * global_scale.x)

func _on_press(mouse: Vector2) -> void:
	if not contains_point(mouse) or _is_covered(mouse):
		return
	if _try_close(mouse):
		return
	_bring_to_front()  # clicking anywhere in the window raises it
	if not _try_start_drag(mouse):
		_try_start_resize(mouse)

func _try_close(mouse: Vector2) -> bool:
	var shape := close_button.shape as RectangleShape2D
	if shape == null:
		return false
	var center := to_local(close_button.global_position)
	var rect := Rect2(center - shape.size / 2.0, shape.size)
	if rect.has_point(to_local(mouse)):
		queue_free()
		return true
	return false

func _try_start_drag(mouse: Vector2) -> bool:
	var shape := top_bar_grab.shape as RectangleShape2D
	if shape == null:
		return false
	var center := to_local(top_bar_grab.global_position)
	var rect := Rect2(center - shape.size / 2.0, shape.size)
	if not rect.has_point(to_local(mouse)):
		return false
	_following_mouse = true
	_mouse_offset = mouse - global_position
	return true

func _try_start_resize(mouse: Vector2) -> void:
	var local := to_local(mouse)
	var rect := Rect2(content.position, content.size * content_scale)
	if not rect.has_point(local):
		return

	var margin := resize_margin / absf(global_scale.x)  # ~10 screen pixels
	_resize_x = 0
	_resize_y = false
	if local.x < rect.position.x + margin:
		_resize_x = -1
	elif local.x > rect.end.x - margin:
		_resize_x = 1
	if local.y > rect.end.y - margin:
		_resize_y = true

	if _resize_x != 0 or _resize_y:
		_drag_start_mouse = mouse
		_drag_start_pos = global_position
		_drag_start_size = window_size

func contains_point(p: Vector2) -> bool:
	return Rect2(Vector2.ZERO, window_size).has_point(to_local(p))

# True if a window drawn above this one is under the point
func _is_covered(p: Vector2) -> bool:
	var parent := get_parent()
	if parent == null:
		return false
	for i in range(get_index() + 1, parent.get_child_count()):
		var sibling = parent.get_child(i)
		if sibling.has_method("contains_point") and sibling.contains_point(p):
			return true
	return false

func _bring_to_front() -> void:
	var parent := get_parent()
	if parent:
		parent.move_child(self, -1)

# Kept for compatibility with any code that calls them
func set_width(width: float) -> void:
	window_size = Vector2(width, window_size.y)

func set_height(height: float) -> void:
	window_size = Vector2(window_size.x, height)

func get_width() -> float:
	return window_size.x

func get_height() -> float:
	return window_size.y

# Stubs so existing editor signal connections don't error.
# Close, drag and resize are all handled by polling in _process.
func _close_button_input(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	pass

func _top_bar_input(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	pass
