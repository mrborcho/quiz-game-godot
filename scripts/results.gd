extends Control

## Pantalla de resultados.

var _result_label: Label
var _detail_label: Label
var _record_label: Label
var _play_again_button: Button
var _menu_button: Button

func _ready() -> void:
	_build_ui()
	GameManager.record_game_result()
	_fill_results()
	await get_tree().process_frame
	_play_again_button.grab_focus()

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

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 0)
	center.add_child(panel)

	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", 32)
	padding.add_theme_constant_override("margin_right", 32)
	padding.add_theme_constant_override("margin_top", 32)
	padding.add_theme_constant_override("margin_bottom", 32)
	panel.add_child(padding)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "Resultados"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("e8f1ff"))
	vbox.add_child(title)

	_result_label = Label.new()
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.add_theme_font_size_override("font_size", 30)
	vbox.add_child(_result_label)

	_detail_label = Label.new()
	_detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_label.add_theme_font_size_override("font_size", 22)
	vbox.add_child(_detail_label)

	_record_label = Label.new()
	_record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_record_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_record_label.add_theme_font_size_override("font_size", 18)
	_record_label.modulate = Color(0.9, 0.9, 0.7)
	vbox.add_child(_record_label)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(spacer)

	_play_again_button = _make_button("Jugar de nuevo")
	_play_again_button.pressed.connect(_on_play_again_pressed)
	vbox.add_child(_play_again_button)

	_menu_button = _make_button("Volver al menú")
	_menu_button.pressed.connect(_on_menu_pressed)
	vbox.add_child(_menu_button)

	_play_again_button.focus_neighbor_bottom = _menu_button.get_path()
	_play_again_button.focus_neighbor_top = _menu_button.get_path()
	_menu_button.focus_neighbor_top = _play_again_button.get_path()
	_menu_button.focus_neighbor_bottom = _play_again_button.get_path()

func _make_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 58)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 24)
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

	var disabled := normal.duplicate()
	disabled.bg_color = Color("2a3448")
	btn.add_theme_stylebox_override("disabled", disabled)

	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	return btn

func _fill_results() -> void:
	_result_label.text = GameManager.get_result_text()
	var total := GameManager.total_questions

	if total <= 0:
		_detail_label.text = "No hubo preguntas en esta partida."
		_record_label.text = GameManager.get_best_score_text()
		return

	if GameManager.game_mode == "multi":
		var best := -1
		var winners: Array[String] = []
		for i in range(clampi(GameManager.player_count, 2, 4)):
			var s := int(GameManager.player_scores[i])
			if s > best:
				best = s
				winners = [GameManager.player_names[i]]
			elif s == best:
				winners.append(GameManager.player_names[i])
		if winners.size() == 1:
			_detail_label.text = "¡Gana %s!" % winners[0]
		else:
			_detail_label.text = "¡Empate entre %s!" % ", ".join(winners)
		_record_label.text = "Modo multijugador (%d jugadores, turnos alternos)" % GameManager.player_count
		return

	var score := GameManager.score
	var percent := float(score) / float(total)
	if percent == 1.0:
		_detail_label.text = "¡Perfecto! Respondiste todo correctamente."
	elif percent >= 0.7:
		_detail_label.text = "¡Muy bien! Buen resultado."
	elif percent >= 0.4:
		_detail_label.text = "Nada mal. Puedes mejorar en la próxima."
	else:
		_detail_label.text = "Sigue practicando. ¡La próxima te irá mejor!"

	var games := int(GameManager.stats.get("games_played", 0))
	_record_label.text = "%s | Partidas jugadas: %d" % [GameManager.get_best_score_text(), games]

func _on_play_again_pressed() -> void:
	GameManager.start_new_game()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null and (event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept")):
		_play_again_button.grab_focus()
		get_viewport().set_input_as_handled()
