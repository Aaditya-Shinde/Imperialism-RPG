extends BoxContainer

@onready var emails = $VBoxContainer/Emails
@onready var font = preload("res://assets/PixelifySans-VariableFont_wght.ttf")

func _ready() -> void:
	for email in Globals.emails:
		var email_node: Control = Control.new()
		var vbox = VBoxContainer.new()
		var grid = HBoxContainer.new()
		grid.add_theme_constant_override("separation", 100)
		
		vbox.add_child(grid)
		
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		email_node.add_child(vbox)
		
		var title = Label.new()
		title.text = email.subject
		
		var company = Label.new()
		company.text = email.company
		
		var accepted_label = Label.new()
		accepted_label.text = "You have been accepted!\n\n Come by our office for an interview!" if email.accepted else "We are sorry to inform\n you that you don't seem\n as a very good fit for us."
		
		grid.add_child(title)
		grid.add_child(company)
		vbox.add_child(accepted_label)
		
		var color_rect = ColorRect.new()
		
		color_rect.custom_minimum_size = Vector2(0, 10)
		
		vbox.add_child(color_rect)
		
		email_node.custom_minimum_size = Vector2(0, 100)
		
		emails.add_child(email_node)
		
		title.add_theme_font_size_override("font_size", 64)
		company.add_theme_font_size_override("font_size", 64)
		accepted_label.add_theme_font_size_override("font_size", 64)
		
		title.add_theme_font_override("font", font)
		company.add_theme_font_override("font", font)
		accepted_label.add_theme_font_override("font", font)
