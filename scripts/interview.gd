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

<<<<<<< Updated upstream
<<<<<<< Updated upstream
# Preparation Phase UI
@onready var prep_panel: PanelContainer = %PrepPanel
@onready var clothes_header: Label = %ClothesHeader
@onready var lang_header: Label = %LanguageHeader
@onready var suit_btn: Button = %SuitButton
@onready var traditional_btn: Button = %TraditionalButton
@onready var outfit_desc_label: Label = %OutfitDescLabel
@onready var english_btn: Button = %EnglishButton
@onready var xhosa_btn: Button = %XhosaButton
@onready var lang_desc_label: Label = %LangDescLabel
=======
=======
>>>>>>> Stashed changes
# Preparation Phase UI (Clothes only; language is chosen globally in main scene)
@onready var prep_panel: PanelContainer = %PrepPanel
@onready var clothes_header: Label = %ClothesHeader
@onready var suit_btn: Button = %SuitButton
@onready var traditional_btn: Button = %TraditionalButton
@onready var outfit_desc_label: Label = %OutfitDescLabel
@onready var global_lang_label: Label = %GlobalLangLabel
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
@onready var start_interview_btn: Button = %StartInterviewButton

# Dialogue Phase UI
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var speaker_label: Label = %SpeakerLabel
@onready var dialogue_text: RichTextLabel = %DialogueText
@onready var next_dialogue_btn: Button = %NextDialogueButton

<<<<<<< Updated upstream
<<<<<<< Updated upstream
# Result Phase UI
=======
# Result Phase UI (No retry allowed)
>>>>>>> Stashed changes
=======
# Result Phase UI (No retry allowed)
>>>>>>> Stashed changes
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_title_label: Label = %ResultTitleLabel
@onready var result_salary_label: Label = %ResultSalaryLabel
@onready var result_breakdown_label: RichTextLabel = %ResultBreakdownLabel
<<<<<<< Updated upstream
<<<<<<< Updated upstream
@onready var retry_btn: Button = %RetryButton
@onready var return_btn: Button = %ReturnButton

enum Outfit { NONE, SUIT, TRADITIONAL }
enum Language { NONE, ENGLISH, XHOSA }

var selected_outfit: Outfit = Outfit.NONE
var selected_language: Language = Language.NONE
=======
=======
>>>>>>> Stashed changes
@onready var return_btn: Button = %ReturnButton

enum Outfit { NONE, SUIT, TRADITIONAL }
enum Language { ENGLISH, XHOSA }

var selected_outfit: Outfit = Outfit.NONE
var selected_language: Language = Language.ENGLISH
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes

var current_job: Job
var dialogue_lines: Array[Dictionary] = []
var dialogue_index: int = 0

var hired: bool = false
var offered_salary: int = 0
var hire_chance: float = 0.0
var colonizer_score: int = 0


func _ready() -> void:
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	_load_job_context()
	_apply_natural_theme()
	_connect_signals()
	_reset_to_prep()


func _load_job_context() -> void:
=======
=======
>>>>>>> Stashed changes
	_load_job_and_language()
	_apply_natural_theme()
	_connect_signals()
	_init_prep()


func _load_job_and_language() -> void:
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
	if Globals.current_interview_job != null:
		current_job = Globals.current_interview_job
	else:
		current_job = Job.create_job("Administrative Assistant", 65000.0, "Standard Corp")

<<<<<<< Updated upstream
<<<<<<< Updated upstream
	var salary_str := _format_currency(int(current_job.sallary))
	job_info_label.text = "%s  |  %s  |  Listed Salary: %s/yr" % [
		String(current_job.company),
		current_job.title,
		salary_str
	]
	company_plate_label.text = String(current_job.company).to_upper() + " — INTERVIEW ROOM"
=======
=======
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes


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
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	# Warm retro-OS parchment panels matching the desktop aesthetic
=======
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
	header_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.22, 0.36, 0.42)))
	stage_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.97, 0.93, 0.84)))
	prep_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.95, 0.92, 0.85)))
	dialogue_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.95, 0.92, 0.85)))
	result_panel.add_theme_stylebox_override("panel", _make_window_style(Color(0.95, 0.92, 0.85)))

	job_info_label.add_theme_color_override("font_color", Color(0.97, 0.95, 0.90))
	phase_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.42))

	var dark_ink := Color(0.18, 0.15, 0.12)
	var muted_ink := Color(0.36, 0.31, 0.26)
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	for lbl in [company_plate_label, applicant_outfit_tag, interviewer_mood_tag, clothes_header, lang_header, result_salary_label]:
		if lbl:
			lbl.add_theme_color_override("font_color", dark_ink)
	for lbl in [outfit_desc_label, lang_desc_label]:
=======
=======
>>>>>>> Stashed changes
	for lbl in [company_plate_label, applicant_outfit_tag, interviewer_mood_tag, clothes_header, result_salary_label]:
		if lbl:
			lbl.add_theme_color_override("font_color", dark_ink)
	for lbl in [outfit_desc_label, global_lang_label]:
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
		if lbl:
			lbl.add_theme_color_override("font_color", muted_ink)

	speaker_label.add_theme_color_override("font_color", Color(0.16, 0.36, 0.48))

	_apply_button_palette(suit_btn, Color(0.84, 0.88, 0.94), Color(0.22, 0.36, 0.56))
	_apply_button_palette(traditional_btn, Color(0.96, 0.85, 0.74), Color(0.76, 0.36, 0.18))
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	_apply_button_palette(english_btn, Color(0.84, 0.88, 0.94), Color(0.22, 0.36, 0.56))
	_apply_button_palette(xhosa_btn, Color(0.82, 0.92, 0.84), Color(0.18, 0.52, 0.32))
	_apply_button_palette(start_interview_btn, Color(0.32, 0.66, 0.42), Color(0.22, 0.50, 0.30), Color(0.98, 0.98, 0.95))
	_apply_button_palette(next_dialogue_btn, Color(0.26, 0.48, 0.62), Color(0.18, 0.36, 0.48), Color(0.98, 0.98, 0.95))
	_apply_button_palette(retry_btn, Color(0.92, 0.78, 0.42), Color(0.76, 0.60, 0.24))
	_apply_button_palette(return_btn, Color(0.86, 0.84, 0.78), Color(0.54, 0.50, 0.44))
=======
	_apply_button_palette(start_interview_btn, Color(0.32, 0.66, 0.42), Color(0.22, 0.50, 0.30), Color(0.98, 0.98, 0.95))
	_apply_button_palette(next_dialogue_btn, Color(0.26, 0.48, 0.62), Color(0.18, 0.36, 0.48), Color(0.98, 0.98, 0.95))
	_apply_button_palette(return_btn, Color(0.26, 0.48, 0.62), Color(0.18, 0.36, 0.48), Color(0.98, 0.98, 0.95))
>>>>>>> Stashed changes
=======
	_apply_button_palette(start_interview_btn, Color(0.32, 0.66, 0.42), Color(0.22, 0.50, 0.30), Color(0.98, 0.98, 0.95))
	_apply_button_palette(next_dialogue_btn, Color(0.26, 0.48, 0.62), Color(0.18, 0.36, 0.48), Color(0.98, 0.98, 0.95))
	_apply_button_palette(return_btn, Color(0.26, 0.48, 0.62), Color(0.18, 0.36, 0.48), Color(0.98, 0.98, 0.95))
>>>>>>> Stashed changes

	var labels := [
		job_info_label, phase_label, company_plate_label,
		applicant_outfit_tag, interviewer_mood_tag,
<<<<<<< Updated upstream
<<<<<<< Updated upstream
		clothes_header, lang_header, outfit_desc_label, lang_desc_label,
=======
		clothes_header, outfit_desc_label, global_lang_label,
>>>>>>> Stashed changes
=======
		clothes_header, outfit_desc_label, global_lang_label,
>>>>>>> Stashed changes
		speaker_label, result_title_label, result_salary_label
	]
	for lbl in labels:
		if lbl:
			lbl.add_theme_font_override("font", font)

	var buttons := [
<<<<<<< Updated upstream
<<<<<<< Updated upstream
		suit_btn, traditional_btn, english_btn, xhosa_btn,
		start_interview_btn, next_dialogue_btn, retry_btn, return_btn
=======
		suit_btn, traditional_btn,
		start_interview_btn, next_dialogue_btn, return_btn
>>>>>>> Stashed changes
=======
		suit_btn, traditional_btn,
		start_interview_btn, next_dialogue_btn, return_btn
>>>>>>> Stashed changes
	]
	for btn in buttons:
		if btn:
			btn.add_theme_font_override("font", font)

	if dialogue_text:
		dialogue_text.add_theme_font_override("normal_font", font)
		dialogue_text.add_theme_font_override("bold_font", font)
		dialogue_text.add_theme_color_override("default_color", dark_ink)
	if result_breakdown_label:
		result_breakdown_label.add_theme_font_override("normal_font", font)
		result_breakdown_label.add_theme_font_override("bold_font", font)
		result_breakdown_label.add_theme_color_override("default_color", dark_ink)


func _connect_signals() -> void:
	suit_btn.pressed.connect(func(): _select_outfit(Outfit.SUIT))
	traditional_btn.pressed.connect(func(): _select_outfit(Outfit.TRADITIONAL))
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	english_btn.pressed.connect(func(): _select_language(Language.ENGLISH))
	xhosa_btn.pressed.connect(func(): _select_language(Language.XHOSA))

	start_interview_btn.pressed.connect(_start_interview)
	next_dialogue_btn.pressed.connect(_advance_dialogue)
	retry_btn.pressed.connect(_reset_to_prep)
=======

	start_interview_btn.pressed.connect(_start_interview)
	next_dialogue_btn.pressed.connect(_advance_dialogue)
>>>>>>> Stashed changes
=======

	start_interview_btn.pressed.connect(_start_interview)
	next_dialogue_btn.pressed.connect(_advance_dialogue)
>>>>>>> Stashed changes
	return_btn.pressed.connect(_return_to_desktop)

	stage_backdrop.draw.connect(_draw_office_backdrop)
	applicant_visual.draw.connect(_draw_applicant)
	interviewer_visual.draw.connect(_draw_interviewer)


<<<<<<< Updated upstream
<<<<<<< Updated upstream
func _reset_to_prep() -> void:
	selected_outfit = Outfit.NONE
	selected_language = Language.NONE
=======
func _init_prep() -> void:
	selected_outfit = Outfit.NONE
>>>>>>> Stashed changes
=======
func _init_prep() -> void:
	selected_outfit = Outfit.NONE
>>>>>>> Stashed changes
	hired = false
	offered_salary = 0

	phase_label.text = "PREPARATION"
	prep_panel.visible = true
	dialogue_panel.visible = false
	result_panel.visible = false

	suit_btn.button_pressed = false
	traditional_btn.button_pressed = false
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	english_btn.button_pressed = false
	xhosa_btn.button_pressed = false
	start_interview_btn.disabled = true

	outfit_desc_label.text = "Choose what to wear to the interview."
	lang_desc_label.text = "Choose what language you will speak."
=======
	start_interview_btn.disabled = true

	outfit_desc_label.text = "Choose what to wear to the interview."
>>>>>>> Stashed changes
=======
	start_interview_btn.disabled = true

	outfit_desc_label.text = "Choose what to wear to the interview."
>>>>>>> Stashed changes
	applicant_outfit_tag.text = "You (Unprepared)"
	interviewer_mood_tag.text = "Interviewer (Waiting)"

	stage_backdrop.queue_redraw()
	applicant_visual.queue_redraw()
	interviewer_visual.queue_redraw()


func _select_outfit(outfit: Outfit) -> void:
	selected_outfit = outfit
	suit_btn.button_pressed = (outfit == Outfit.SUIT)
	traditional_btn.button_pressed = (outfit == Outfit.TRADITIONAL)

	if outfit == Outfit.SUIT:
		outfit_desc_label.text = "3-Piece Suit: Tailored Western jacket, waistcoat, and tie. Matches colonial corporate norms."
		applicant_outfit_tag.text = "You (3-Piece Suit)"
	else:
		outfit_desc_label.text = "Traditional Wear (Umbhaco): Classic South African Xhosa woven wrap with geometric trim and beaded collar."
		applicant_outfit_tag.text = "You (Traditional Wear)"

	applicant_visual.queue_redraw()
<<<<<<< Updated upstream
<<<<<<< Updated upstream
	_update_start_button()


func _select_language(lang: Language) -> void:
	selected_language = lang
	english_btn.button_pressed = (lang == Language.ENGLISH)
	xhosa_btn.button_pressed = (lang == Language.XHOSA)

	if lang == Language.ENGLISH:
		lang_desc_label.text = "English: Speak in formal corporate English favored by colonial institutions."
	else:
		lang_desc_label.text = "isiXhosa: Speak in your native South African language."

	_update_start_button()


func _update_start_button() -> void:
	start_interview_btn.disabled = (selected_outfit == Outfit.NONE or selected_language == Language.NONE)
=======
	start_interview_btn.disabled = (selected_outfit == Outfit.NONE)
>>>>>>> Stashed changes
=======
	start_interview_btn.disabled = (selected_outfit == Outfit.NONE)
>>>>>>> Stashed changes


func _start_interview() -> void:
	prep_panel.visible = false
	dialogue_panel.visible = true
	result_panel.visible = false
	phase_label.text = "INTERVIEW IN PROGRESS"

	_evaluate_interview()
	_build_dialogue()
	dialogue_index = 0
	_show_current_dialogue()
	interviewer_visual.queue_redraw()


func _evaluate_interview() -> void:
	colonizer_score = 0
	if selected_outfit == Outfit.SUIT:
		colonizer_score += 1
	if selected_language == Language.ENGLISH:
		colonizer_score += 1

	var base_salary := float(current_job.sallary)

	match colonizer_score:
		2:
			hire_chance = 0.90
			hired = randf() < hire_chance
			offered_salary = int(round(base_salary * randf_range(1.15, 1.30)))
			interviewer_mood_tag.text = "Interviewer (Impressed)"
		1:
			hire_chance = 0.50
			hired = randf() < hire_chance
			offered_salary = int(round(base_salary * randf_range(0.70, 0.85)))
			interviewer_mood_tag.text = "Interviewer (Skeptical)"
		_:
			hire_chance = 0.15
			hired = randf() < hire_chance
			offered_salary = int(round(base_salary * randf_range(0.45, 0.55)))
			interviewer_mood_tag.text = "Interviewer (Dismissive)"


func _build_dialogue() -> void:
	dialogue_lines.clear()
	var company := String(current_job.company)
	var role := current_job.title

	var attire_reaction := ""
	if selected_outfit == Outfit.SUIT:
		attire_reaction = "Good morning. I must say, that three-piece suit shows you understand how we present ourselves at %s." % company
	else:
		attire_reaction = "Hmm... I see you've chosen traditional South African attire today. That's certainly... unconventional for %s." % company

	dialogue_lines.append({
		"speaker": "Interviewer (%s)" % company,
		"text": attire_reaction
	})

	var applicant_line := ""
	if selected_language == Language.ENGLISH:
		applicant_line = "Thank you for having me. I am well-prepared for the %s role and eager to contribute to the team." % role
	else:
		applicant_line = "Molo, enkosi ngokundimema. Ndikulungele ukusebenza njenge-%s kwaye ndiza kusebenza ngokuzimisela." % role

	dialogue_lines.append({
		"speaker": "You (%s)" % ("English" if selected_language == Language.ENGLISH else "isiXhosa"),
		"text": applicant_line
	})

	var lang_reaction := ""
	if colonizer_score == 2:
		lang_reaction = "Eloquent, polished, and dressed the part. You fit right into our leadership culture. Let's talk compensation."
	elif colonizer_score == 1:
		if selected_language == Language.XHOSA:
			lang_reaction = "I appreciate the sharp suit, though our executives expect fluent English in client rooms. That limits where we can place you."
		else:
			lang_reaction = "Your English is strong, though our partners prefer standard Western corporate dress. We may have to adjust the tier."
	else:
		lang_reaction = "I'm sorry, but between the traditional dress and speaking isiXhosa, our board won't view you as a cultural fit for a senior pay grade."

	dialogue_lines.append({
		"speaker": "Interviewer (%s)" % company,
		"text": lang_reaction
	})


func _show_current_dialogue() -> void:
	var entry := dialogue_lines[dialogue_index]
	speaker_label.text = entry["speaker"]
	dialogue_text.text = entry["text"]
	if dialogue_index >= dialogue_lines.size() - 1:
		next_dialogue_btn.text = "See Decision"
	else:
		next_dialogue_btn.text = "Next"


func _advance_dialogue() -> void:
	dialogue_index += 1
	if dialogue_index < dialogue_lines.size():
		_show_current_dialogue()
	else:
		_show_results()


func _show_results() -> void:
	dialogue_panel.visible = false
	result_panel.visible = true
	phase_label.text = "INTERVIEW RESULT"

	var outfit_name := "3-Piece Suit (Colonial/Western)" if selected_outfit == Outfit.SUIT else "Traditional South African Wear (Umbhaco)"
	var lang_name := "English (Colonial)" if selected_language == Language.ENGLISH else "isiXhosa (Indigenous)"
	var base_str := _format_currency(int(current_job.sallary))
	var chance_pct := int(round(hire_chance * 100.0))

	if hired:
		result_title_label.text = "OFFER EXTENDED!"
		result_title_label.add_theme_color_override("font_color", Color(0.14, 0.52, 0.24))
		var offer_str := _format_currency(offered_salary)
		result_salary_label.text = "Offered Salary: %s/yr  (Listed: %s/yr)" % [offer_str, base_str]

		Globals.hired_jobs.append({
			"company": String(current_job.company),
			"title": current_job.title,
			"salary": offered_salary,
			"score": colonizer_score
		})
	else:
		result_title_label.text = "APPLICATION REJECTED"
		result_title_label.add_theme_color_override("font_color", Color(0.72, 0.18, 0.18))
		result_salary_label.text = "Offered Salary: $0/yr  (Listed: %s/yr)" % base_str

	var insight := ""
	match colonizer_score:
		2:
			insight = "By adopting both Western dress and the English language, you matched the colonizer's expectations—giving you the highest chance of being hired (%d%%) and a higher-paying offer above the listed salary." % chance_pct
		1:
			insight = "You assimilated halfway, leaving your hire odds at %d%% and reducing your pay tier below the listed salary. Partial conformity is penalized." % chance_pct
		_:
			insight = "By keeping your traditional attire and native language, your hire odds dropped to %d%%, and any offer is pushed down to the lowest pay tier—showing how linguistic and cultural imperialism rewards those who look and sound like the colonizers." % chance_pct

	result_breakdown_label.text = "[b]Choices:[/b] %s  +  %s\n[b]Hire Probability:[/b] %d%%  (Colonial Alignment: %d/2)\n\n%s" % [
		outfit_name,
		lang_name,
		chance_pct,
		colonizer_score,
		insight
	]


func _return_to_desktop() -> void:
	Globals.current_interview_job = null
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _format_currency(amount: int) -> String:
	var s := str(amount)
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return "$" + out


# --- Colorful Sunlit Office Interior Backdrop ---

func _draw_office_backdrop() -> void:
	var w := stage_backdrop.size.x
	var h := stage_backdrop.size.y

<<<<<<< Updated upstream
<<<<<<< Updated upstream
	# Warm sunlit wall & sage-teal wainscoting
=======
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
	stage_backdrop.draw_rect(Rect2(0, 0, w, h), Color(0.96, 0.90, 0.78))
	stage_backdrop.draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color(0.56, 0.72, 0.66))
	stage_backdrop.draw_rect(Rect2(0, h * 0.62, w, 4), Color(0.36, 0.28, 0.20))

<<<<<<< Updated upstream
<<<<<<< Updated upstream
	# Bright window in center with blue sky, sun, and green hills
=======
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
	var win_w := 180.0
	var win_h := 110.0
	var wx := (w - win_w) * 0.5
	var wy := 18.0
	stage_backdrop.draw_rect(Rect2(wx, wy, win_w, win_h), Color(0.52, 0.80, 0.96))
	stage_backdrop.draw_circle(Vector2(wx + 142, wy + 28), 16, Color(1.0, 0.90, 0.42))
	stage_backdrop.draw_rect(Rect2(wx, wy + 72, win_w, 38), Color(0.36, 0.68, 0.40))
	stage_backdrop.draw_rect(Rect2(wx, wy, win_w, win_h), Color(0.36, 0.26, 0.18), false, 4.0)
	stage_backdrop.draw_line(Vector2(wx + win_w * 0.5, wy), Vector2(wx + win_w * 0.5, wy + win_h), Color(0.36, 0.26, 0.18), 3.0)
	stage_backdrop.draw_line(Vector2(wx, wy + win_h * 0.5), Vector2(wx + win_w, wy + win_h * 0.5), Color(0.36, 0.26, 0.18), 3.0)

<<<<<<< Updated upstream
<<<<<<< Updated upstream
	# Framed wall art (left)
	stage_backdrop.draw_rect(Rect2(24, 28, 52, 40), Color(0.92, 0.58, 0.32))
	stage_backdrop.draw_rect(Rect2(24, 28, 52, 40), Color(0.36, 0.26, 0.18), false, 3.0)

	# Potted plant (right)
=======
	stage_backdrop.draw_rect(Rect2(24, 28, 52, 40), Color(0.92, 0.58, 0.32))
	stage_backdrop.draw_rect(Rect2(24, 28, 52, 40), Color(0.36, 0.26, 0.18), false, 3.0)

>>>>>>> Stashed changes
=======
	stage_backdrop.draw_rect(Rect2(24, 28, 52, 40), Color(0.92, 0.58, 0.32))
	stage_backdrop.draw_rect(Rect2(24, 28, 52, 40), Color(0.36, 0.26, 0.18), false, 3.0)

>>>>>>> Stashed changes
	stage_backdrop.draw_rect(Rect2(w - 58, h * 0.62 - 26, 28, 26), Color(0.76, 0.40, 0.24))
	stage_backdrop.draw_circle(Vector2(w - 44, h * 0.62 - 38), 18, Color(0.24, 0.62, 0.32))
	stage_backdrop.draw_circle(Vector2(w - 54, h * 0.62 - 44), 12, Color(0.32, 0.72, 0.38))

<<<<<<< Updated upstream
<<<<<<< Updated upstream
	# Warm mahogany office desk across the bottom
=======
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
	stage_backdrop.draw_rect(Rect2(0, h - 22, w, 22), Color(0.48, 0.28, 0.16))
	stage_backdrop.draw_rect(Rect2(0, h - 24, w, 4), Color(0.66, 0.42, 0.24))


# --- Colorful Pixel-Style Character Portraits ---

func _draw_applicant() -> void:
	var w := applicant_visual.size.x
	var h := applicant_visual.size.y
	var cx := w * 0.5

	applicant_visual.draw_rect(Rect2(0, 0, w, h), Color(0.98, 0.95, 0.88))
	applicant_visual.draw_rect(Rect2(0, 0, w, h), Color(0.28, 0.24, 0.20), false, 3.0)

	var skin := Color(0.45, 0.28, 0.18)
	applicant_visual.draw_rect(Rect2(cx - 24, 24, 48, 48), skin)
	applicant_visual.draw_rect(Rect2(cx - 24, 18, 48, 14), Color(0.08, 0.08, 0.09))
	applicant_visual.draw_rect(Rect2(cx - 12, 42, 6, 6), Color(0.08, 0.08, 0.09))
	applicant_visual.draw_rect(Rect2(cx + 6, 42, 6, 6), Color(0.08, 0.08, 0.09))

	if selected_outfit == Outfit.SUIT:
		applicant_visual.draw_rect(Rect2(cx - 42, 76, 84, 84), Color(0.16, 0.24, 0.38))
		applicant_visual.draw_rect(Rect2(cx - 12, 76, 24, 34), Color(0.96, 0.96, 0.98))
		applicant_visual.draw_rect(Rect2(cx - 18, 96, 36, 64), Color(0.24, 0.32, 0.46))
		applicant_visual.draw_rect(Rect2(cx - 4, 78, 8, 38), Color(0.76, 0.18, 0.20))
	elif selected_outfit == Outfit.TRADITIONAL:
		applicant_visual.draw_rect(Rect2(cx - 42, 76, 84, 84), Color(0.92, 0.82, 0.62))
		applicant_visual.draw_rect(Rect2(cx - 42, 76, 84, 28), Color(0.82, 0.40, 0.16))
		applicant_visual.draw_rect(Rect2(cx - 42, 104, 84, 6), Color(0.12, 0.12, 0.12))
		applicant_visual.draw_rect(Rect2(cx - 42, 134, 84, 6), Color(0.12, 0.12, 0.12))
		applicant_visual.draw_rect(Rect2(cx - 24, 72, 48, 12), Color(0.98, 0.98, 0.98))
		applicant_visual.draw_rect(Rect2(cx - 18, 75, 10, 6), Color(0.16, 0.62, 0.90))
		applicant_visual.draw_rect(Rect2(cx + 8, 75, 10, 6), Color(0.90, 0.24, 0.24))
		applicant_visual.draw_rect(Rect2(cx - 4, 75, 8, 6), Color(0.96, 0.82, 0.22))
	else:
		applicant_visual.draw_rect(Rect2(cx - 38, 76, 76, 84), Color(0.32, 0.56, 0.72))


func _draw_interviewer() -> void:
	var w := interviewer_visual.size.x
	var h := interviewer_visual.size.y
	var cx := w * 0.5

	interviewer_visual.draw_rect(Rect2(0, 0, w, h), Color(0.98, 0.95, 0.88))
	interviewer_visual.draw_rect(Rect2(0, 0, w, h), Color(0.28, 0.24, 0.20), false, 3.0)

	var skin := Color(0.86, 0.72, 0.62)
	interviewer_visual.draw_rect(Rect2(cx - 24, 24, 48, 48), skin)
	interviewer_visual.draw_rect(Rect2(cx - 24, 18, 48, 12), Color(0.32, 0.24, 0.16))
	interviewer_visual.draw_rect(Rect2(cx - 12, 42, 6, 6), Color(0.12, 0.12, 0.14))
	interviewer_visual.draw_rect(Rect2(cx + 6, 42, 6, 6), Color(0.12, 0.12, 0.14))

<<<<<<< Updated upstream
	if dialogue_panel.visible or result_panel.visible:
		if colonizer_score == 2:
			interviewer_visual.draw_rect(Rect2(cx - 8, 58, 16, 4), Color(0.18, 0.58, 0.28))
		elif colonizer_score == 1:
			interviewer_visual.draw_rect(Rect2(cx - 8, 58, 16, 3), Color(0.35, 0.35, 0.35))
		else:
			interviewer_visual.draw_rect(Rect2(cx - 8, 60, 16, 4), Color(0.72, 0.22, 0.22))

=======
>>>>>>> Stashed changes
	interviewer_visual.draw_rect(Rect2(cx - 42, 76, 84, 84), Color(0.16, 0.20, 0.28))
	interviewer_visual.draw_rect(Rect2(cx - 12, 76, 24, 32), Color(0.96, 0.96, 0.98))
	interviewer_visual.draw_rect(Rect2(cx - 4, 78, 8, 36), Color(0.86, 0.68, 0.22))
