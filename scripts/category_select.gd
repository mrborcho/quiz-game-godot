extends Control

var _buttons: Array[Button] = []

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("000000") if GameManager.high_contrast else Color("141b26")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	margin.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 0)
	center.add_child(panel)

	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", 24)
	padding.add_theme_constant_override("margin_right", 24)
	padding.add_theme_constant_override("margin_top", 20)
	padding.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(padding)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "Elige categoría/paquete"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color("e8f1ff"))
	vbox.add_child(title)

	var cats: Array[String] = ["Todas"]
	for c in QuestionLoader.get_categories():
		cats.append(c)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	vbox.add_child(grid)

	for c in cats:
		var btn := _make_button(c)
		if c == GameManager.selected_category:
			btn.text = "✔ " + c
		btn.pressed.connect(_on_cat_pressed.bind(c))
		grid.add_child(btn)
		_buttons.append(btn)

	var back := _make_button("Volver")
	back.pressed.connect(_on_back)
	vbox.add_child(back)
	_buttons.append(back)

	for i in range(_buttons.size()):
		var b = _buttons[i]
		var prev = _buttons[(i - 1 + _buttons.size()) % _buttons.size()]
		var next = _buttons[(i + 1) % _buttons.size()]
		b.focus_neighbor_top = prev.get_path()
		b.focus_neighbor_bottom = next.get_path()

	await get_tree().process_frame
	for b in _buttons:
		if b.text.replace("✔ ", "") == GameManager.selected_category:
			b.grab_focus()
			return
	if _buttons.size() > 0:
		_buttons[0].grab_focus()

func _on_cat_pressed(cat: String) -> void:
	GameManager.selected_category = cat
	GameManager.save_data()
	get_tree().change_scene_to_file("res://scenes/setup.tscn")

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/setup.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back()

func _make_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(320, 56)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 22)
	btn.focus_mode = Control.FOCUS_ALL
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("243247")
	normal.border_color = Color("4f6b8a")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	normal.set_content_margin_all(12)
	btn.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("31465e")
	btn.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = Color("1c2838")
	btn.add_theme_stylebox_override("pressed", pressed)
	var focus := normal.duplicate()
	focus.bg_color = Color("345a7a")
	focus.border_color = Color("e8f1ff")
	focus.set_border_width_all(5)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	return btn
