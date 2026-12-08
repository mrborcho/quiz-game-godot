extends Control

var _back_button: Button

func _ready() -> void:
	_build_ui()
	await get_tree().process_frame
	_back_button.grab_focus()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("000000") if GameManager.high_contrast else Color("141b26")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var bg2 := ColorRect.new()
	bg2.color = Color(0, 0, 0, 0) if GameManager.high_contrast else Color(0.3, 0.6, 1.0, 0.05)
	bg2.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg2)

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
	vbox.add_theme_constant_override("separation", 10)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "Logros"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color("e8f1ff"))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "%s · %d/%d desbloqueados" % [GameManager.get_current_profile_name(), GameManager.get_unlocked_achievements_count(), GameManager.get_achievement_defs().size()]
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 18)
	sub.modulate = Color(0.9, 0.9, 0.75)
	vbox.add_child(sub)

	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	vbox.add_child(list)

	for defn in GameManager.get_achievement_defs():
		var unlocked := GameManager.is_achievement_unlocked(str(defn.get("id", "")))
		var row := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color("243247") if unlocked else Color("1a2432")
		style.border_color = Color("7ec8ff") if unlocked else Color("44566d")
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		style.set_content_margin_all(10)
		row.add_theme_stylebox_override("panel", style)
		list.add_child(row)

		var lbl := Label.new()
		var mark := "✅" if unlocked else "⬜"
		lbl.text = "%s %s — %s" % [mark, str(defn.get("name", "")), str(defn.get("desc", ""))]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 18)
		if not unlocked:
			lbl.modulate = Color(0.8, 0.85, 0.9, 0.85)
		row.add_child(lbl)

	_back_button = Button.new()
	_back_button.text = "Volver"
	_back_button.custom_minimum_size = Vector2(0, 52)
	_back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_back_button.add_theme_font_size_override("font_size", 22)
	_back_button.focus_mode = Control.FOCUS_ALL
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("243247")
	normal.border_color = Color("4f6b8a")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	normal.set_content_margin_all(12)
	_back_button.add_theme_stylebox_override("normal", normal)
	var focus := normal.duplicate()
	focus.bg_color = Color("345a7a")
	focus.border_color = Color("e8f1ff")
	focus.set_border_width_all(5)
	_back_button.add_theme_stylebox_override("focus", focus)
	var hover := normal.duplicate()
	hover.bg_color = Color("31465e")
	_back_button.add_theme_stylebox_override("hover", hover)
	_back_button.add_theme_color_override("font_color", Color.WHITE)
	_back_button.add_theme_color_override("font_focus_color", Color.WHITE)
	_back_button.add_theme_color_override("font_hover_color", Color.WHITE)
	_back_button.pressed.connect(_on_back_pressed)
	vbox.add_child(_back_button)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")):
		_back_button.grab_focus()
		get_viewport().set_input_as_handled()
