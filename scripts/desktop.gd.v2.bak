extends Node2D

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")
@onready var lang_label: Label = $LanguageBar/HBox/LangLabel
@onready var english_btn: Button = $LanguageBar/HBox/EnglishBtn
@onready var xhosa_btn: Button = $LanguageBar/HBox/XhosaBtn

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

func _on_notes_pressed() -> void:
	var win: Application = preload("res://scenes/application.tscn").instantiate()
	add_child(win)
	win.content_scale = Vector2(0.3, 0.3)
	win.add_content(preload("res://scenes/apps/notes.tscn").instantiate())

func _email_button_pressed() -> void:
	var win: Application = preload("res://scenes/application.tscn").instantiate()
	add_child(win)
	win.content_scale = Vector2(0.1, 0.1)
	win.set_background(Color(0.2, 0.2, 0.2))
	win.add_content(preload("res://scenes/apps/email.tscn").instantiate())

func _on_jobs_pressed() -> void:
	var win = preload("res://scenes/application.tscn").instantiate()
	add_child(win)
	win.content_scale = Vector2(0.1, 0.1)
	win.set_background(Color(0.2, 0.2, 0.2))
	win.add_content(preload("res://scenes/apps/jobs.tscn").instantiate())
