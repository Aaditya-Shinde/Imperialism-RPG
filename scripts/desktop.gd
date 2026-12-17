extends Node2D

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")
@onready var lang_label: Label = $CanvasModulate/LanguageBar/HBox/LangLabel
@onready var english_btn: Button = $CanvasModulate/LanguageBar/HBox/EnglishBtn
@onready var xhosa_btn: Button = $CanvasModulate/LanguageBar/HBox/XhosaBtn

const LOCALE_BY_LANG := {
	"english": "en",
	"xhosa": "xh"
}

const UI_TEXT := {
	"english": {
		"lang_label": "Language:",
		"english_btn": "English",
		"xhosa_btn": "Xhosa"
	},
	"xhosa": {
		"lang_label": "Ulwimi:",
		"english_btn": "IsiNgesi",
		"xhosa_btn": "IsiXhosa"
	}
}


func _ready() -> void:
	for node in [lang_label, english_btn, xhosa_btn]:
		if node:
			node.add_theme_font_override("font", font)

	if english_btn and not english_btn.pressed.is_connected(_on_english_pressed):
		english_btn.pressed.connect(_on_english_pressed)
	if xhosa_btn and not xhosa_btn.pressed.is_connected(_on_xhosa_pressed):
		xhosa_btn.pressed.connect(_on_xhosa_pressed)

	if not ("selected_language" in Globals) or String(Globals.selected_language).strip_edges().is_empty():
		Globals.selected_language = "english"

	_apply_language_state(String(Globals.selected_language), false)


func _on_english_pressed() -> void:
	_set_language("english")


func _on_xhosa_pressed() -> void:
	_set_language("xhosa")


func _set_language(lang: String) -> void:
	var normalized := lang.strip_edges().to_lower()
	if not UI_TEXT.has(normalized):
		normalized = "english"

	Globals.selected_language = normalized
	_apply_language_state(normalized, true)


func _apply_language_state(lang: String, notify_listeners: bool) -> void:
	var locale: String = LOCALE_BY_LANG.get(lang, "en")
	if TranslationServer.get_locale() != locale:
		TranslationServer.set_locale(locale)

	_sync_language_buttons(lang)
	_update_language_ui(lang)

	if notify_listeners:
		if Globals.has_signal("language_changed"):
			Globals.emit_signal("language_changed", lang)
		elif Globals.has_method("set_language"):
			Globals.set_language(lang)
		get_tree().call_group("language_listeners", "on_language_changed", lang)


func _sync_language_buttons(lang: String) -> void:
	if english_btn:
		english_btn.button_pressed = (lang == "english")
	if xhosa_btn:
		xhosa_btn.button_pressed = (lang == "xhosa")


func _update_language_ui(lang: String) -> void:
	var strings: Dictionary = UI_TEXT.get(lang, UI_TEXT["english"])
	if lang_label:
		lang_label.text = strings["lang_label"]
	if english_btn:
		english_btn.text = strings["english_btn"]
	if xhosa_btn:
		xhosa_btn.text = strings["xhosa_btn"]


func _process(_delta: float) -> void:
	var current := String(Globals.selected_language).strip_edges().to_lower() if ("selected_language" in Globals) else "english"
	var expected_english := (current == "english")
	var expected_xhosa := (current == "xhosa")
	if english_btn and english_btn.button_pressed != expected_english:
		_apply_language_state(current, false)
	elif xhosa_btn and xhosa_btn.button_pressed != expected_xhosa:
		_apply_language_state(current, false)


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
