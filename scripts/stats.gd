extends Control

## Pantalla de estadísticas.

var _stats_label: Label
var _achievements_button: Button
var _reset_button: Button
var _back_button: Button
var _confirm_reset := false

func _ready() -> void:
	_build_ui()
	_refresh()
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
	margin.add_theme_constant_override("margin_top", 40)
	margin.add_theme_constant_override("margin_bottom", 40)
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
	panel.custom_minimum_size = Vector2(620, 0)
	center.add_child(panel)

	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", 28)
	padding.add_theme_constant_override("margin_right", 28)
	padding.add_theme_constant_override("margin_top", 28)
	padding.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(padding)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "Estadísticas"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color("e8f1ff"))
	vbox.add_child(title)

	_stats_label = Label.new()
	_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_label.add_theme_font_size_override("font_size", 24)
	vbox.add_child(_stats_label)

	_achievements_button = _make_button("Ver logros")
	_achievements_button.pressed.connect(_on_achievements_pressed)
	vbox.add_child(_achievements_button)

	_reset_button = _make_button("Borrar estadísticas")
	_reset_button.pressed.connect(_on_reset_pressed)
	vbox.add_child(_reset_button)

	_back_button = _make_button("Volver")
	_back_button.pressed.connect(_on_back_pressed)
	vbox.add_child(_back_button)

	_achievements_button.focus_neighbor_bottom = _reset_button.get_path()
	_achievements_button.focus_neighbor_top = _back_button.get_path()
	_reset_button.focus_neighbor_top = _achievements_button.get_path()
	_reset_button.focus_neighbor_bottom = _back_button.get_path()
	_back_button.focus_neighbor_top = _reset_button.get_path()
	_back_button.focus_neighbor_bottom = _achievements_button.get_path()

func _refresh() -> void:
	var games := int(GameManager.stats.get("games_played", 0))
	var best_score := int(GameManager.stats.get("best_score", 0))
	var best_total := int(GameManager.stats.get("best_total", 0))
	var total_correct := int(GameManager.stats.get("total_correct", 0))
	var total_answered := int(GameManager.stats.get("total_answered", 0))
	var accuracy := 0
	if total_answered > 0:
		accuracy = int(round((float(total_correct) / float(total_answered)) * 100.0))

	var best_text := "Sin récord todavía"
	if best_total > 0:
		best_text = "%d / %d" % [best_score, best_total]

	var ach := "%d/%d" % [GameManager.get_unlocked_achievements_count(), GameManager.get_achievement_defs().size()]
	var cat_lines := ""
	var cs = GameManager.stats.get("category_stats", {})
	if typeof(cs) == TYPE_DICTIONARY and not cs.is_empty():
		# ordenar por nombre
		var keys := []
		for k in cs.keys():
			keys.append(str(k))
		keys.sort()
		cat_lines = "\n\nPor categoría:"
		for k in keys:
			var entry = cs[k]
			if typeof(entry) != TYPE_DICTIONARY:
				continue
			var a := int(entry.get("answered", 0))
			var c := int(entry.get("correct", 0))
			var pct := 0
			if a > 0:
				pct = int(round((float(c) / float(a)) * 100.0))
			cat_lines += "\n- %s: %d/%d (%d%%)" % [k, c, a, pct]
	_stats_label.text = "Perfil: %s\n\nPartidas jugadas: %d\nMejor resultado: %s\nAciertos totales: %d / %d\nPrecisión: %d%%\nLogros: %s%s" % [
		GameManager.get_current_profile_name(), games, best_text, total_correct, total_answered, accuracy, ach, cat_lines
	]

	_confirm_reset = false
	_reset_button.text = "Borrar estadísticas"

func _on_reset_pressed() -> void:
	if not _confirm_reset:
		_confirm_reset = true
		_reset_button.text = "Confirmar borrado (pulsa otra vez)"
		return
	GameManager.reset_stats()
	_refresh()
	_back_button.grab_focus()

func _on_achievements_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/achievements.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null and (event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept")):
		_back_button.grab_focus()
		get_viewport().set_input_as_handled()

func _make_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 58)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 22)
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("243247")
	normal.border_color = Color("4f6b8a")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	normal.set_content_margin_all(12)
	btn.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate()
	hover.bg_color = Color("36455f")
	btn.add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate()
	pressed.bg_color = Color("22304a")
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
