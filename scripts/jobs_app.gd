extends BoxContainer

@onready var jobs = $VBoxContainer/Jobs
@onready var font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")

func _ready() -> void:
	refresh_jobs()
	Globals.jobs_updated.connect(refresh_jobs)

func refresh_jobs():
	for child in jobs.get_children():
		child.queue_free()

	for job in Globals.jobs:
		var job_node: Control = Control.new()
		var vbox = VBoxContainer.new()
		var grid = HBoxContainer.new()
<<<<<<< Updated upstream
<<<<<<< Updated upstream
		grid.add_theme_constant_override("separation", 100)
=======
		grid.add_theme_constant_override("separation", 60)
>>>>>>> Stashed changes
=======
		grid.add_theme_constant_override("separation", 60)
>>>>>>> Stashed changes

		vbox.add_child(grid)
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		job_node.add_child(vbox)

		var title = Label.new()
		title.text = job.title

		var company = Label.new()
		company.text = job.company

<<<<<<< Updated upstream
<<<<<<< Updated upstream
=======
		var salary = Label.new()
		salary.text = "$" + str(int(job.sallary / 1000.0)) + "k/yr"

>>>>>>> Stashed changes
=======
		var salary = Label.new()
		salary.text = "$" + str(int(job.sallary / 1000.0)) + "k/yr"

>>>>>>> Stashed changes
		var apply_button = Button.new()
		apply_button.text = "Apply"
		apply_button.pressed.connect(func():
			job_node.queue_free()
			Globals.remove_job(job)
			await get_tree().create_timer(2.5).timeout
			Globals.add_email(Email.create_email("Job Interview From " + job.company + "!", job.company, true, job))
		)

		grid.add_child(title)
		grid.add_child(company)
		grid.add_child(salary)
		grid.add_child(apply_button)

		var color_rect = ColorRect.new()
		color_rect.custom_minimum_size = Vector2(0, 10)
		vbox.add_child(color_rect)

		job_node.custom_minimum_size = Vector2(0, 100)
		jobs.add_child(job_node)

<<<<<<< Updated upstream
<<<<<<< Updated upstream
		title.add_theme_font_size_override("font_size", 64)
		company.add_theme_font_size_override("font_size", 64)
		apply_button.add_theme_font_size_override("font_size", 64)

		title.add_theme_font_override("font", font)
		company.add_theme_font_override("font", font)
=======
=======
>>>>>>> Stashed changes
		for lbl in [title, company, salary]:
			lbl.add_theme_font_size_override("font_size", 56)
			lbl.add_theme_font_override("font", font)
		apply_button.add_theme_font_size_override("font_size", 56)
		apply_button.add_theme_font_override("font", font)
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
