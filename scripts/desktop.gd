extends Node2D

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")
@onready var lang_label: Label = $CanvasModulate/LanguageBar/HBox/LangLabel
@onready var english_btn: Button = $CanvasModulate/LanguageBar/HBox/EnglishBtn
@onready var xhosa_btn: Button = $CanvasModulate/LanguageBar/HBox/XhosaBtn

func _ready() -> void:
	for node in [lang_label, english_btn, xhosa_btn]:
		if node:
			node.add_theme_font_override("font", font)

	english_btn.pressed.connect(func(): _set_language("english"))
	xhosa_btn.pressed.connect(func(): _set_language("xhosa"))
	_sync_language_buttons()

func _set_language(lang: String) -> void:
	Globals.selected_language = lang
	_sync_language_buttons()

func _sync_language_buttons() -> void:
	english_btn.button_pressed = (Globals.selected_language == "english")
	xhosa_btn.button_pressed = (Globals.selected_language == "xhosa")

func _process(_delta: float) -> void:
	pass

func _open_app(app_scene: PackedScene, scale_val: Vector2, bg_color: Variant = null) -> void:
	var win: Application = preload("res://scenes/application.tscn").instantiate()
	add_child(win)
	win.content_scale = scale_val
	if bg_color != null:
		win.set_background(bg_color)
	win.global_position += Vector2(randf_range(-40.0, 40.0), randf_range(-25.0, 25.0))
	win.add_content(app_scene.instantiate())

func _on_notes_pressed() -> void:
	_open_app(preload("res://scenes/apps/notes.tscn"), Vector2(0.3, 0.3))

func _email_button_pressed() -> void:
	_open_app(preload("res://scenes/apps/email.tscn"), Vector2(0.1, 0.1), Color(0.2, 0.2, 0.2))

func _on_jobs_pressed() -> void:
	_open_app(preload("res://scenes/apps/jobs.tscn"), Vector2(0.1, 0.1), Color(0.2, 0.2, 0.2))
