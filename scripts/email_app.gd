extends BoxContainer

@onready var emails = $VBoxContainer/Emails
@onready var font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")

func _ready():
	refresh_emails()
	Globals.email_updated.connect(refresh_emails)
	queue_redraw()

func refresh_emails() -> void:
	for child in emails.get_children():
		child.queue_free()

	for email in Globals.emails:
		var panel = PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var vbox = VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.add_child(vbox)

		var grid = HBoxContainer.new()
		grid.add_theme_constant_override("separation", 100)
		vbox.add_child(grid)

		var title = Label.new()
		title.text = email.subject

		var company = Label.new()
		company.text = email.company

		var accepted_label = Label.new()
		accepted_label.text = "You have been accepted!\n\n Come by our office for an interview!" if email.accepted else "We are sorry to inform\n you that you don't seem\n as a very good fit for us."

		var goto_button = Button.new()
		goto_button.text = "Go To Interview" if email.accepted else "Dismiss"
		goto_button.pressed.connect(func():
			panel.queue_free()
			Globals.remove_email(email)
			if email.accepted:
				Globals.current_interview_job = email.job if email.job != null else Job.create_job("Applicant", 65000.0, email.company)
				get_tree().change_scene_to_file("res://scenes/walk_to_interview.tscn")
		)

		for button in [title, company, accepted_label, goto_button]:
			button.add_theme_font_size_override("font_size", 64)
			button.add_theme_font_override("font", font)

		grid.add_child(title)
		grid.add_child(company)
		grid.add_child(goto_button)
		vbox.add_child(accepted_label)

		var color_rect = ColorRect.new()
		color_rect.custom_minimum_size = Vector2(0, 10)
		vbox.add_child(color_rect)

		emails.add_child(panel)
