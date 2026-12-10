extends Node2D

@onready var content = $Content
@onready var top_bar = $TopBar
@onready var top_bar_grab = $TopBar/Area2D/CollisionShape2D
@onready var close_button = $TopBar/Area2D2/CollisionShape2D

@export var resize_margin: float = 10.0
@export var min_size: Vector2 = Vector2(150, 100)

var _following_mouse := false
var _mouse_offset := Vector2.ZERO

var _resize_x := 0 # -1 left, 1 right, 0 none
var _resize_y := false # bottom only; the top is the title bar
var _was_pressed := false
var _drag_start_mouse := Vector2.ZERO
var _drag_start_pos := Vector2.ZERO
var _drag_start_size := Vector2.ZERO

func _ready() -> void:
	# Shapes are shared between instances unless duplicated, so resizing one
	# window would resize the hitboxes of every other window
	top_bar_grab.shape = top_bar_grab.shape.duplicate()
	close_button.shape = close_button.shape.duplicate()
	set_width(get_width())

func _process(_delta: float) -> void:
	var pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var mouse := get_global_mouse_position()

	if not pressed:
		_following_mouse = false
		_resize_x = 0
		_resize_y = false
	elif not _was_pressed:
		_try_start_resize(mouse)
	_was_pressed = pressed

	if _following_mouse:
		global_position = mouse - _mouse_offset
		return

	if _resize_x != 0 or _resize_y:
		var d := mouse - _drag_start_mouse
		var new_w := _drag_start_size.x
		var new_h := _drag_start_size.y
		if _resize_x == 1:
			new_w = maxf(min_size.x, _drag_start_size.x + d.x)
		elif _resize_x == -1:
			new_w = maxf(min_size.x, _drag_start_size.x - d.x)
		if _resize_y:
			new_h = maxf(min_size.y, _drag_start_size.y + d.y)
		set_width(new_w)
		set_height(new_h)
		if _resize_x == -1:
			# keep the right edge fixed, using the width we actually got
			global_position.x = _drag_start_pos.x + (_drag_start_size.x - get_width())

func _try_start_resize(mouse: Vector2) -> void:
	# Only inside the content area, so the title bar never resizes
	if not content.get_global_rect().has_point(mouse):
		return
	if _is_covered(mouse):
		return

	var rect: Rect2 = content.get_global_rect()
	_resize_x = 0
	_resize_y = false
	if mouse.x < rect.position.x + resize_margin:
		_resize_x = -1
	elif mouse.x > rect.end.x - resize_margin:
		_resize_x = 1
	if mouse.y > rect.end.y - resize_margin:
		_resize_y = true

	if _resize_x != 0 or _resize_y:
		_bring_to_front()
		_drag_start_mouse = mouse
		_drag_start_pos = global_position
		_drag_start_size = Vector2(get_width(), get_height())

# True if a window drawn above this one is under the point
func contains_point(p: Vector2) -> bool:
	return Rect2(global_position, Vector2(get_width(), get_height())).has_point(p)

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

func set_width(width: float) -> void:
	content.size.x = width
	top_bar.size.x = width

	var bar_h: float = top_bar.size.y
	if top_bar_grab.shape is RectangleShape2D and close_button.shape is RectangleShape2D:
		var close_w: float = close_button.shape.size.x
		var grab_w := maxf(0.0, width - close_w)
		top_bar_grab.shape.size = Vector2(grab_w, bar_h)
		# local to TopBar, no global_position or w_init math needed
		top_bar_grab.position = Vector2(grab_w / 2.0, bar_h / 2.0)
		close_button.position = Vector2(width - close_w / 2.0, bar_h / 2.0)

func set_height(height: float) -> void:
	content.size.y = maxf(0.0, height - top_bar.size.y)

func get_width() -> float:
	return content.size.x

func get_height() -> float:
	return content.size.y + top_bar.size.y

func _close_button_input(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _is_covered(get_global_mouse_position()):
			return
		get_viewport().set_input_as_handled()
		queue_free()

func _top_bar_input(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse := get_global_mouse_position()
		if _is_covered(mouse):
			return
		_bring_to_front()
		_following_mouse = true
		_mouse_offset = mouse - global_position
		get_viewport().set_input_as_handled()
