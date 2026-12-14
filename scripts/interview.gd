extends Control

@onready var font: Font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")

# Header UI
@onready var header_panel: PanelContainer = %HeaderPanel
@onready var job_info_label: Label = %JobInfoLabel
@onready var phase_label: Label = %PhaseLabel

# Stage / Visuals
@onready var stage_panel: PanelContainer = %StagePanel
@onready var stage_backdrop: Control = %StageBackdrop
@onready var company_plate_label: Label = %CompanyPlateLabel
@onready var applicant_visual: Control = %ApplicantVisual
@onready var interviewer_visual: Control = %InterviewerVisual
@onready var applicant_outfit_tag: Label = %ApplicantOutfitTag
@onready var interviewer_mood_tag: Label = %InterviewerMoodTag

# Preparation Phase UI (Clothes only; language is chosen globally in main scene)
@onready var prep_panel: PanelContainer = %PrepPanel
@onready var clothes_header: Label = %ClothesHeader
@onready var suit_btn: Button = %SuitButton
@onready var traditional_btn: Button = %TraditionalButton
@onready var outfit_desc_label: Label = %OutfitDescLabel
@onready var global_lang_label: Label = %GlobalLangLabel
@onready var start_interview_btn: Button = %StartInterviewButton

# Dialogue Phase UI
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var speaker_label: Label = %SpeakerLabel
@onready var dialogue_text: RichTextLabel = %DialogueText
@onready var next_dialogue_btn: Button = %NextDialogueButton

# Result Phase UI (No retry allowed)
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_title_label: Label = %ResultTitleLabel
@onready var result_salary_label: Label = %ResultSalaryLabel
@onready var result_breakdown_label: RichTextLabel = %ResultBreakdownLabel
@onready var return_btn: Button = %ReturnButton

enum Outfit { NONE, SUIT, TRADITIONAL }
enum Language { ENGLISH, XHOSA }

var selected_outfit: Outfit = Outfit.NONE
var selected_language: Language = Language.ENGLISH

var current_job: Job
var dialogue_lines: Array[Dictionary] = []
var dialogue_index: int = 0

var hired: bool = false
var offered_salary: int = 0
var hire_chance: float = 0.0
var colonizer_score: int = 0


func _ready() -> void:
	_load_job_and_language()
	_apply_natural_theme()
	_connect_signals()
	_init_prep()


func _load_job_and_language() -> void:
	if Globals.current_interview_job != null:
		current_job = Globals.current_interview_job
	else:
		current_job = Job.create_job("Administrative Assistant", 65000.0, "Standard Corp")

	selected_language = Language.XHOSA if Globals.selected_language == "xhosa" else Language.ENGLISH
	var lang_display := "isiXhosa" if selected_language == Language.XHOSA else "English"

	var salary_str := _format_currency(int(current_job.sallary))
	job_info_label.text = "%s  |  %s  |  Listed: %s/yr  |  Language: %s" % [
		String(current_job.company),
		current_job.title,
		salary_str,
		lang_display
	]
	company_plate_label.text = String(current_job.company).to_upper() + " — INTERVIEW ROOM"
	global_lang_label.text = "Spoken Language (from Desktop): %s" % lang_display


func _make_window_style(bg: Color, border: Color = Color(0.24, 0.20, 0.16)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _make_button_style(bg: Color, border: Color = Color(0.24, 0.20, 0.16)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 4
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _apply_button_palette(btn: Button, normal_bg: Color, active_bg: Color, text_color: Color = Color(0.16, 0.14, 0.12)) -> void:
	btn.add_theme_stylebox_override("normal", _make_button_style(normal_bg))
	btn.add_theme_stylebox_override("hover", _make_button_style(normal_bg.lightened(0.08)))
	btn.add_theme_stylebox_override("pressed", _make_button_style(active_bg))
	btn.add_theme_stylebox_override("disabled", _make_button_style(Color(0.82, 0.80, 0.76), Color(0.55, 0.52, 0.48)))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", Color(0.98, 0.97, 0.94))
	btn.add_theme_color_override("font_disabled_color", Color(0.48, 0.46, 0.42))


func _apply_natural_theme() -> void:
	header_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.22, 0.36, 0.42)))
	stage_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.97, 0.93, 0.84)))
	prep_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.95, 0.92, 0.85)))
	dialogue_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.95, 0.92, 0.85)))
	result_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.95, 0.92, 0.85)))

	job_info_label.add_theme_color_override("font_color", Color(0.97, 0.95, 0.90))
	phase_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.42))

	var dark_ink := Color(0.18, 0.15, 0.12)
	var muted_ink := Color(0.36, 0.31, 0.26)
	for lbl in [company_plate_label, applicant_outfit_tag, interviewer_mood_tag, clothes_header, result_salary_label]:
		if lbl:
			lbl.add_theme_color_override("font_color", dark_ink)
	for lbl in [outfit_desc_label, global_lang_label]:
		if lbl:
			lbl.add_theme_color_override("font_color", muted_ink)

	for node in [
		job_info_label, phase_label, company_plate_label,
		applicant_outfit_tag, interviewer_mood_tag, clothes_header,
		outfit_desc_label, global_lang_label, speaker_label,
		result_title_label, result_salary_label
	]:
		if node:
			node.add_theme_font_override("font", font)

	for rtl in [dialogue_text, result_breakdown_label]:
		if rtl:
			rtl.add_theme_font_override("normal_font", font)
			rtl.add_theme_color_override("default_color", dark_ink)

	for btn in [suit_btn, traditional_btn]:
		if btn:
			btn.add_theme_font_override("font", font)
			_apply_button_palette(btn, Color(0.88, 0.84, 0.76), Color(0.24, 0.42, 0.50))

	for btn in [start_interview_btn, next_dialogue_btn, return_btn]:
		if btn:
			btn.add_theme_font_override("font", font)
			_apply_button_palette(btn, Color(0.76, 0.86, 0.74), Color(0.22, 0.46, 0.32))


func _connect_signals() -> void:
	suit_btn.pressed.connect(func(): _select_outfit(Outfit.SUIT))
	traditional_btn.pressed.connect(func(): _select_outfit(Outfit.TRADITIONAL))
	start_interview_btn.pressed.connect(_start_interview)
	next_dialogue_btn.pressed.connect(_advance_dialogue)
	return_btn.pressed.connect(_return_to_desktop)

	stage_backdrop.draw.connect(_draw_stage)
	applicant_visual.draw.connect(_draw_applicant)
	interviewer_visual.draw.connect(_draw_interviewer)


func _init_prep() -> void:
	selected_outfit = Outfit.NONE
	phase_label.text = "PHASE 1: PREPARATION"
	prep_panel.visible = true
	dialogue_panel.visible = false
	result_panel.visible = false

	suit_btn.button_pressed = false
	traditional_btn.button_pressed = false
	outfit_desc_label.text = "Select an outfit before entering the interview."
	applicant_outfit_tag.text = "Outfit: Unselected"
	interviewer_mood_tag.text = "Interviewer: Waiting"
	start_interview_btn.disabled = true

	_redraw_stage()


func _select_outfit(outfit: Outfit) -> void:
	selected_outfit = outfit
	suit_btn.button_pressed = (outfit == Outfit.SUIT)
	traditional_btn.button_pressed = (outfit == Outfit.TRADITIONAL)

	if outfit == Outfit.SUIT:
		outfit_desc_label.text = "Western Business Suit — Appeals to corporate expectations."
		applicant_outfit_tag.text = "Outfit: Business Suit"
	else:
		outfit_desc_label.text = "Traditional Xhosa Attire — Honors cultural heritage and authenticity."
		applicant_outfit_tag.text = "Outfit: Traditional Attire"

	start_interview_btn.disabled = false
	_redraw_stage()


func _start_interview() -> void:
	if selected_outfit == Outfit.NONE:
		return

	_evaluate_interview()
	_build_dialogue()

	phase_label.text = "PHASE 2: INTERVIEW"
	prep_panel.visible = false
	dialogue_panel.visible = true
	result_panel.visible = false

	dialogue_index = 0
	_show_current_dialogue()
	_redraw_stage()


func _evaluate_interview() -> void:
	# Calculate cultural assimilation vs. authenticity alignment based on job pay tier
	var is_high_pay := current_job.sallary >= 80000.0
	var is_mid_pay := current_job.sallary >= 45000.0 and not is_high_pay

	colonizer_score = 0
	if selected_outfit == Outfit.SUIT:
		colonizer_score += 50
	if selected_language == Language.ENGLISH:
		colonizer_score += 50

	if is_high_pay:
		# High-paying corporate roles reward Western assimilation
		hire_chance = 0.20 + (colonizer_score / 100.0) * 0.70
	elif is_mid_pay:
		# Mid-tier suburban roles are balanced
		hire_chance = 0.55 + (0.15 if selected_outfit == Outfit.SUIT else 0.0)
	else:
		# Local/rural roles value cultural authenticity (isiXhosa + Traditional attire)
		hire_chance = 0.25 + ((100 - colonizer_score) / 100.0) * 0.65

	hire_chance = clampf(hire_chance, 0.10, 0.95)
	hired = randf() <= hire_chance

	var multiplier := 1.0
	if selected_outfit == Outfit.SUIT and is_high_pay:
		multiplier += 0.08
	elif selected_outfit == Outfit.TRADITIONAL and not is_high_pay:
		multiplier += 0.08
	offered_salary = int(round(current_job.sallary * multiplier))


func _build_dialogue() -> void:
	var company := String(current_job.company)
	var lang_is_xhosa := selected_language == Language.XHOSA
	var outfit_is_trad := selected_outfit == Outfit.TRADITIONAL

	dialogue_lines = [
		{
			"speaker": "Interviewer (%s)" % company,
			"text": "Welcome to %s. Please have a seat so we can discuss the %s position." % [company, current_job.title]
		},
		{
			"speaker": "You",
			"text": "Molo! Ndinovuyo ukuba lapha namhlanje." if lang_is_xhosa else "Good morning! Thank you for having me in today."
		},
		{
			"speaker": "Interviewer (%s)" % company,
			"text": (
				"I see you came dressed in traditional attire and spoke in isiXhosa."
				if (lang_is_xhosa and outfit_is_trad) else
				"Your presentation certainly reflects our corporate standards."
				if (not lang_is_xhosa and not outfit_is_trad) else
				"Interesting combination of attire and communication style for our workplace."
			)
		},
		{
			"speaker": "Interviewer (%s)" % company,
			"text": "We have made our hiring decision. Let's review the outcome."
		}
	]


func _show_current_dialogue() -> void:
	if dialogue_index >= dialogue_lines.size():
		_show_results()
		return

	var line := dialogue_lines[dialogue_index]
	speaker_label.text = line["speaker"]
	dialogue_text.text = line["text"]
	next_dialogue_btn.text = "See Decision" if dialogue_index == dialogue_lines.size() - 1 else "Next ->"
	interviewer_mood_tag.text = "Interviewer: Listening (%d/%d)" % [dialogue_index + 1, dialogue_lines.size()]


func _advance_dialogue() -> void:
	dialogue_index += 1
	_show_current_dialogue()


func _show_results() -> void:
	phase_label.text = "PHASE 3: DECISION"
	prep_panel.visible = false
	dialogue_panel.visible = false
	result_panel.visible = true

	var outfit_str := "Traditional Xhosa Attire" if selected_outfit == Outfit.TRADITIONAL else "Business Suit"
	var lang_str := "isiXhosa" if selected_language == Language.XHOSA else "English"
	var chance_pct := int(round(hire_chance * 100.0))

	if hired:
		result_title_label.text = "HIRED! Welcome to %s" % String(current_job.company)
		result_title_label.add_theme_color_override("font_color", Color(0.14, 0.48, 0.24))
		result_salary_label.text = "Final Offer: %s / year" % _format_currency(offered_salary)
		interviewer_mood_tag.text = "Interviewer: Impressed"
	else:
		result_title_label.text = "NOT SELECTED"
		result_title_label.add_theme_color_override("font_color", Color(0.68, 0.18, 0.18))
		result_salary_label.text = "Offer: $0 (Position not offered)"
		interviewer_mood_tag.text = "Interviewer: Declined"

	result_breakdown_label.text = (
		"• Role: %s\n" % current_job.title +
		"• Attire Chosen: %s\n" % outfit_str +
		"• Language Spoken: %s\n" % lang_str +
		"• Estimated Fit / Hire Odds: %d%%" % chance_pct
	)
	_redraw_stage()


func _return_to_desktop() -> void:
	Globals.current_interview_job = null
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _format_currency(amount: int) -> String:
	var s := str(abs(amount))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-$" if amount < 0 else "$") + out


func _redraw_stage() -> void:
	stage_backdrop.queue_redraw()
	applicant_visual.queue_redraw()
	interviewer_visual.queue_redraw()


func _draw_stage() -> void:
	var rect := Rect2(Vector2.ZERO, stage_backdrop.size)
	stage_backdrop.draw_rect(rect, Color(0.92, 0.87, 0.77))
	# Desk across lower third
	var desk_y := rect.size.y * 0.68
	stage_backdrop.draw_rect(Rect2(0, desk_y, rect.size.x, rect.size.y - desk_y), Color(0.45, 0.30, 0.18))


func _draw_applicant() -> void:
	var cx := applicant_visual.size.x * 0.5
	var cy := applicant_visual.size.y * 0.55
	var torso_color := Color(0.45, 0.45, 0.48)
	if selected_outfit == Outfit.SUIT:
		torso_color = Color(0.16, 0.22, 0.34)
	elif selected_outfit == Outfit.TRADITIONAL:
		torso_color = Color(0.86, 0.48, 0.16)

	applicant_visual.draw_rect(Rect2(cx - 22, cy - 10, 44, 52), torso_color)
	applicant_visual.draw_circle(Vector2(cx, cy - 28), 16, Color(0.55, 0.36, 0.24))


func _draw_interviewer() -> void:
	var cx := interviewer_visual.size.x * 0.5
	var cy := interviewer_visual.size.y * 0.55
	interviewer_visual.draw_rect(Rect2(cx - 22, cy - 10, 44, 52), Color(0.24, 0.26, 0.30))
	interviewer_visual.draw_circle(Vector2(cx, cy - 28), 16, Color(0.76, 0.60, 0.48))
