extends Node2D

@onready var content = $Content
@onready var top_bar = $TopBar

var _following_mouse = false
var mouse_off

var resizing_x = false
var resizing_y = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (resizing_x):
		set_width(get_global_mouse_position().x - global_position.x)
	if (resizing_y):
		set_height(get_global_mouse_position().y - global_position.y)
	
	if (_following_mouse):
		global_position = get_global_mouse_position() - mouse_off
	
	pass
	
func set_width(width):
	var size = content.get_size()
	content.set_size(Vector2(width, size.y))
	size = top_bar.get_size()
	top_bar.set_size(Vector2(width, size.y))

func set_height(height):
	var size = content.get_size()
	var top_bar_height = top_bar.get_size().y
	content.set_size(Vector2(size.x, height-top_bar_height))


func _close_button_input(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if (event.is_action("left_click")):
		queue_free()

func _top_bar_input(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_following_mouse = true
			mouse_off = get_global_mouse_position() - global_position
		else:
			_following_mouse = false
			mouse_off = null
