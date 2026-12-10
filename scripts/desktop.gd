extends Node2D

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _on_notes_pressed() -> void:
	var win: Application = preload("res://scenes/application.tscn").instantiate()
	add_child(win)
	win.content_scale = Vector2(0.3, 0.3)
	win.add_content(preload("res://scenes/apps/notes.tscn").instantiate())


func _email_button_pressed() -> void:
	var win: Application = preload("res://scenes/application.tscn").instantiate()
	add_child(win)
	win.content_scale = Vector2(0.01, 0.01)
	win.add_content(preload("res://scenes/apps/email.tscn").instantiate())

func _on_jobs_pressed() -> void:
	var win = preload("res://scenes/application.tscn").instantiate()
	add_child(win)
	win.add_content(preload("res://scenes/apps/notes.tscn").instantiate())
