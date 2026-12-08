extends Control

## Pantalla de juego: muestra preguntas y opciones.

const DEFAULT_TIME_PER_QUESTION := 15

var _question_label: Label
var _progress_label: Label
var _score_label: Label
var _timer_label: Label
var _category_label: Label
var _feedback_label: Label
var _options_container: VBoxContainer
var _next_timer: Timer
var _countdown_timer: Timer
var _timer_bar: ProgressBar
var _question_panel: PanelContainer

var _option_buttons: Array[Button] = []
var _answering_locked: bool = false
var _time_left: int = DEFAULT_TIME_PER_QUESTION
var _time_per_question: int = DEFAULT_TIME_PER_QUESTION

# Pase de mando (2 jugadores)
var _handoff_overlay: ColorRect
var _handoff_label: Label
var _handoff_countdown_label: Label
var _handoff_button: Button
var _handoff_timer: Timer
var _handoff_time_left: int = 3
var _handoff_active: bool = false
const HANDOFF_SECONDS := 3

func _ready() -> void:
	_time_per_question = GameManager.time_per_question
	_build_ui()
	if GameManager.total_questions == 0:
		GameManager.start_new_game()
	if GameManager.total_questions == 0:
		_show_no_questions()
		return
	_show_current_question()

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
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 12)
	margin.add_child(root_vbox)

	# Top bar
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 16)
	root_vbox.add_child(top_bar)

	_progress_label = Label.new()
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_label.add_theme_font_size_override("font_size", 20)
	top_bar.add_child(_progress_label)

	_timer_label = Label.new()
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_timer_label.add_theme_font_size_override("font_size", 22)
	top_bar.add_child(_timer_label)

	_score_label = Label.new()
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_score_label.add_theme_font_size_override("font_size", 20)
	top_bar.add_child(_score_label)

	_category_label = Label.new()
	_category_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_category_label.add_theme_font_size_override("font_size", 22)
	_category_label.modulate = Color(0.9, 0.95, 1.0, 1.0)
	root_vbox.add_child(_category_label)

	# Question panel
	_question_panel = PanelContainer.new()
	_question_panel.size_flags_vertical = Control.SIZE_FILL
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("1c2736")
	panel_style.border_color = Color("7ec8ff")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(16)
	_question_panel.add_theme_stylebox_override("panel", panel_style)
	root_vbox.add_child(_question_panel)

	var q_margin := MarginContainer.new()
	q_margin.add_theme_constant_override("margin_left", 24)
	q_margin.add_theme_constant_override("margin_right", 24)
	q_margin.add_theme_constant_override("margin_top", 20)
	q_margin.add_theme_constant_override("margin_bottom", 20)
	_question_panel.add_child(q_margin)

	_question_label = Label.new()
	_question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_question_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_question_label.add_theme_font_size_override("font_size", 36)
	_question_label.custom_minimum_size = Vector2(0, 100)
	_question_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_margin.add_child(_question_label)

	_timer_bar = ProgressBar.new()
	_timer_bar.custom_minimum_size = Vector2(0, 18)
	_timer_bar.show_percentage = false
	_timer_bar.max_value = 100
	_timer_bar.value = 100
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(1,1,1,0.12)
	bar_bg.set_corner_radius_all(8)
	_timer_bar.add_theme_stylebox_override("background", bar_bg)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("7ec8ff")
	bar_fill.set_corner_radius_all(8)
	_timer_bar.add_theme_stylebox_override("fill", bar_fill)
	root_vbox.add_child(_timer_bar)

	# Options
	_options_container = VBoxContainer.new()
	_options_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_options_container.add_theme_constant_override("separation", 12)
	root_vbox.add_child(_options_container)

	for i in range(4):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 58)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 22)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_style_answer_button(btn)
		btn.pressed.connect(_on_option_pressed.bind(i))
		_options_container.add_child(btn)
		_option_buttons.append(btn)

	# Feedback
	_feedback_label = Label.new()
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback_label.add_theme_font_size_override("font_size", 22)
	_feedback_label.custom_minimum_size = Vector2(0, 28)
	root_vbox.add_child(_feedback_label)

	# Back hint
	var hint := Label.new()
	hint.text = "Táctil: toca una opción | Mando/TV: D-pad + A/Enter | Volver: Esc/B"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.85, 0.85, 0.9, 0.8)
	root_vbox.add_child(hint)

	var menu_btn := Button.new()
	menu_btn.text = "Volver al menú"
	menu_btn.custom_minimum_size = Vector2(220, 44)
	menu_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu_btn.add_theme_font_size_override("font_size", 18)
	menu_btn.focus_mode = Control.FOCUS_ALL
	_style_answer_button(menu_btn)
	menu_btn.pressed.connect(_on_menu_pressed)
	root_vbox.add_child(menu_btn)

	_next_timer = Timer.new()
	_next_timer.one_shot = true
	_next_timer.timeout.connect(_on_next_timeout)
	add_child(_next_timer)

	_countdown_timer = Timer.new()
	_countdown_timer.one_shot = false
	_countdown_timer.wait_time = 1.0
	_countdown_timer.timeout.connect(_on_countdown_tick)
	add_child(_countdown_timer)

	_handoff_timer = Timer.new()
	_handoff_timer.one_shot = false
	_handoff_timer.wait_time = 1.0
	_handoff_timer.timeout.connect(_on_handoff_tick)
	add_child(_handoff_timer)

	_build_handoff_overlay()
	_setup_focus_neighbors()

func _setup_focus_neighbors() -> void:
	for i in range(_option_buttons.size()):
		var btn := _option_buttons[i]
		var prev := _option_buttons[(i - 1 + _option_buttons.size()) % _option_buttons.size()]
		var next := _option_buttons[(i + 1) % _option_buttons.size()]
		btn.focus_neighbor_top = prev.get_path()
		btn.focus_neighbor_bottom = next.get_path()
		btn.focus_neighbor_left = btn.get_path()
		btn.focus_neighbor_right = btn.get_path()

func _show_current_question() -> void:
	_answering_locked = false
	_feedback_label.text = ""
	_feedback_label.modulate = Color.WHITE

	if GameManager.is_game_over():
		get_tree().change_scene_to_file("res://scenes/results.tscn")
		return

	var q := GameManager.get_current_question()
	if q.is_empty():
		get_tree().change_scene_to_file("res://scenes/results.tscn")
		return

	_progress_label.text = GameManager.get_progress_text()
	_score_label.text = GameManager.get_score_text()
	var cat_text := "Categoría: %s" % str(q.get("category", "General"))
	if GameManager.game_mode == "multi":
		var pidx := GameManager.get_current_player_index()
		var colors := [Color("7ec8ff"), Color("ffd37a"), Color("9dffb0"), Color("ff9fb0")]
		var pcolor: Color = colors[pidx % colors.size()]
		_category_label.text = "► Turno: %s  |  %s" % [GameManager.get_current_player_name(), cat_text]
		_category_label.add_theme_color_override("font_color", pcolor)
		_category_label.add_theme_font_size_override("font_size", 26)
	else:
		_category_label.text = cat_text
		_category_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0, 1.0))
		_category_label.add_theme_font_size_override("font_size", 20)
	_question_label.text = str(q.get("question", ""))

	var options: Array = q.get("options", [])
	for i in range(_option_buttons.size()):
		var btn := _option_buttons[i]
		_reset_button_style(btn)
		if i < options.size():
			btn.visible = true
			btn.disabled = false
			btn.text = str(options[i])
		else:
			btn.visible = false
			btn.disabled = true

	# Temporizador
	var is_practice := (GameManager.game_mode == "solo" and GameManager.solo_mode == "practice")
	if GameManager.game_mode == "solo" and GameManager.solo_mode == "timeattack":
		# Temporizador global (no reiniciar por pregunta)
		_time_left = GameManager.time_attack_left
		_update_timer_label()
		if not _countdown_timer.is_stopped():
			pass
		else:
			_countdown_timer.start()
	else:
		_countdown_timer.stop()
		if _time_per_question > 0 and not is_practice:
			_time_left = _time_per_question
			_update_timer_label()
			_countdown_timer.start()
		else:
			_timer_label.text = "Práctica (sin tiempo)" if is_practice else "Sin tiempo"
			_timer_label.modulate = Color(0.8, 0.9, 1.0)
			_timer_bar.visible = false

	# Animación de entrada (sutil)
	if GameManager.animations_enabled:
		_question_panel.modulate = Color(1,1,1,0)
		var tween := create_tween()
		tween.tween_property(_question_panel, "modulate", Color(1,1,1,1), 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		for i in range(_option_buttons.size()):
			var btn := _option_buttons[i]
			if not btn.visible:
				continue
			btn.modulate = Color(1,1,1,0)
			var bt := create_tween()
			bt.tween_interval(0.03 * i)
			bt.tween_property(btn, "modulate", Color(1,1,1,1), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_question_panel.modulate = Color(1,1,1,1)

	# Enfocar primera opción visible (importante para mando/TV)
	await get_tree().process_frame
	if not _answering_locked:
		for btn in _option_buttons:
			if btn.visible and not btn.disabled:
				btn.grab_focus()
				break

func _on_option_pressed(index: int) -> void:
	if _answering_locked:
		return
	if GameManager.is_game_over():
		return
	_answering_locked = true
	if not (GameManager.game_mode == "solo" and GameManager.solo_mode == "timeattack"):
		_countdown_timer.stop()

	var q := GameManager.get_current_question()
	var correct_index := int(q.get("correct_index", -1))
	var correct_text := _get_option_text_from_question(q, correct_index)
	var was_correct := GameManager.submit_answer(index)
	if was_correct:
		AudioManager.play_correct()
	else:
		AudioManager.play_wrong()

	_apply_answer_feedback(index, correct_index, correct_text, was_correct, false)
	_score_label.text = GameManager.get_score_text()
	_next_timer.start(1.4)

func _on_countdown_tick() -> void:
	if _answering_locked and not (GameManager.game_mode == "solo" and GameManager.solo_mode == "timeattack"):
		return
	_time_left -= 1
	if _time_left < 0:
		_time_left = 0
	if GameManager.game_mode == "solo" and GameManager.solo_mode == "timeattack":
		GameManager.time_attack_left = _time_left
	_update_timer_label()
	if _time_left <= 0:
		if GameManager.game_mode == "solo" and GameManager.solo_mode == "timeattack":
			_handle_timeattack_end()
		else:
			_handle_timeout()

func _handle_timeattack_end() -> void:
	if GameManager.time_attack_left <= 0 and _feedback_label.text == "¡Tiempo!":
		return
	_countdown_timer.stop()
	GameManager.time_attack_left = 0
	_answering_locked = true
	_feedback_label.text = "¡Tiempo!"
	_feedback_label.modulate = Color(1.0, 0.75, 0.4)
	for btn in _option_buttons:
		btn.disabled = true
	_next_timer.start(1.0)

func _handle_timeout() -> void:
	if _answering_locked:
		return
	_answering_locked = true
	if not (GameManager.game_mode == "solo" and GameManager.solo_mode == "timeattack"):
		_countdown_timer.stop()

	var q := GameManager.get_current_question()
	var correct_index := int(q.get("correct_index", -1))
	var correct_text := _get_option_text_from_question(q, correct_index)
	# Tiempo agotado cuenta como intento fallido (avanza la pregunta sin sumar punto).
	GameManager.submit_answer(-1)
	AudioManager.play_wrong()

	_apply_answer_feedback(-1, correct_index, correct_text, false, true)
	_score_label.text = GameManager.get_score_text()
	_next_timer.start(1.4)

func _apply_answer_feedback(selected_index: int, correct_index: int, correct_text: String, was_correct: bool, timed_out: bool) -> void:
	for i in range(_option_buttons.size()):
		var btn := _option_buttons[i]
		btn.disabled = true
		if i == correct_index:
			btn.modulate = Color(0.45, 1.0, 0.55)
		elif i == selected_index and not was_correct:
			btn.modulate = Color(1.0, 0.45, 0.45)
		else:
			btn.modulate = Color(0.75, 0.75, 0.75, 0.9)

	# Animación sutil de feedback
	if GameManager.animations_enabled:
		if correct_index >= 0 and correct_index < _option_buttons.size():
			var correct_btn := _option_buttons[correct_index]
			correct_btn.pivot_offset = correct_btn.size / 2
			var t := create_tween()
			t.tween_property(correct_btn, "scale", Vector2(1.03, 1.03), 0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			t.tween_property(correct_btn, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		if not was_correct and selected_index >= 0 and selected_index < _option_buttons.size():
			var wrong_btn := _option_buttons[selected_index]
			var start_x := wrong_btn.position.x
			var tw := create_tween()
			tw.tween_property(wrong_btn, "position:x", start_x - 6, 0.04)
			tw.tween_property(wrong_btn, "position:x", start_x + 6, 0.06)
			tw.tween_property(wrong_btn, "position:x", start_x - 3, 0.05)
			tw.tween_property(wrong_btn, "position:x", start_x, 0.04)

	_feedback_label.modulate = Color(1,1,1,0)
	if timed_out:
		_feedback_label.text = "Tiempo agotado. Respuesta: %s" % correct_text
		_feedback_label.modulate = Color(1.0, 0.75, 0.4, 0.0)
	elif was_correct:
		_feedback_label.text = "¡Correcto!"
		_feedback_label.modulate = Color(0.4, 1.0, 0.5, 0.0)
	else:
		_feedback_label.text = "Incorrecto. Respuesta: %s" % correct_text
		_feedback_label.modulate = Color(1.0, 0.55, 0.55, 0.0)
	if GameManager.animations_enabled:
		var ft := create_tween()
		ft.tween_property(_feedback_label, "modulate:a", 1.0, 0.15)
	else:
		_feedback_label.modulate.a = 1.0

func _get_option_text_from_question(q: Dictionary, index: int) -> String:
	var options: Array = q.get("options", [])
	if index >= 0 and index < options.size():
		return str(options[index])
	return ""

func _on_next_timeout() -> void:
	if GameManager.is_game_over():
		get_tree().change_scene_to_file("res://scenes/results.tscn")
		return
	if _should_show_handoff():
		_start_handoff()
	else:
		_show_current_question()

func _should_show_handoff() -> bool:
	return GameManager.game_mode == "multi" and GameManager.current_question_index > 0 and not GameManager.is_game_over()

func _start_handoff() -> void:
	_handoff_active = true
	_handoff_time_left = HANDOFF_SECONDS
	_handoff_label.text = "Pasa el mando a %s" % GameManager.get_current_player_name()
	_update_handoff_countdown_label()
	_handoff_overlay.visible = true
	if GameManager.animations_enabled:
		_handoff_overlay.modulate = Color(1,1,1,0)
		var tw := create_tween()
		tw.tween_property(_handoff_overlay, "modulate", Color(1,1,1,1), 0.2)
	else:
		_handoff_overlay.modulate = Color(1,1,1,1)
	_handoff_timer.start()
	await get_tree().process_frame
	_handoff_button.grab_focus()

func _on_handoff_tick() -> void:
	if not _handoff_active:
		return
	_handoff_time_left -= 1
	if _handoff_time_left < 0:
		_handoff_time_left = 0
	_update_handoff_countdown_label()
	if _handoff_time_left <= 0:
		_finish_handoff()

func _finish_handoff() -> void:
	if not _handoff_active:
		return
	_handoff_active = false
	_handoff_timer.stop()
	_handoff_overlay.visible = false
	_show_current_question()

func _on_handoff_ready_pressed() -> void:
	_finish_handoff()

func _on_menu_pressed() -> void:
	_next_timer.stop()
	_countdown_timer.stop()
	_handoff_timer.stop()
	_handoff_active = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _update_handoff_countdown_label() -> void:
	_handoff_countdown_label.text = "Siguiente turno en %d..." % _handoff_time_left

func _show_no_questions() -> void:
	_question_label.text = "No se encontraron preguntas. Revisa data/questions.json."
	_progress_label.text = ""
	_score_label.text = ""
	_timer_label.text = ""
	_category_label.text = ""
	_feedback_label.text = "Presiona Esc/B para volver al menú."
	for btn in _option_buttons:
		btn.visible = false

func _update_timer_label() -> void:
	_timer_label.text = "Tiempo: %ds" % _time_left
	if _time_per_question > 0:
		_timer_bar.max_value = _time_per_question
		_timer_bar.visible = true
		if GameManager.animations_enabled:
			var tween := create_tween()
			tween.tween_property(_timer_bar, "value", float(_time_left), 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			_timer_bar.value = float(_time_left)
	else:
		_timer_bar.visible = false
	if _time_left <= 5:
		_timer_label.modulate = Color(1.0, 0.5, 0.5)
		_timer_bar.modulate = Color(1.0, 0.4, 0.4)
	else:
		_timer_label.modulate = Color(1.0, 0.95, 0.6)
		_timer_bar.modulate = Color(0.6, 0.85, 1.0)

func _reset_button_style(btn: Button) -> void:
	btn.modulate = Color.WHITE
	btn.add_theme_color_override("font_disabled_color", Color.WHITE)

func _style_answer_button(btn: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("243247")
	normal.border_color = Color("4f6b8a")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)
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

	var disabled := normal.duplicate()
	disabled.bg_color = Color("243247")
	disabled.border_color = Color("55677d")
	disabled.set_border_width_all(2)
	btn.add_theme_stylebox_override("disabled", disabled)

	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color.WHITE)

func _build_handoff_overlay() -> void:
	_handoff_overlay = ColorRect.new()
	_handoff_overlay.color = Color(0.05, 0.07, 0.12, 0.92)
	_handoff_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_handoff_overlay.visible = false
	_handoff_overlay.z_index = 10
	add_child(_handoff_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_handoff_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	margin.add_child(vbox)

	_handoff_label = Label.new()
	_handoff_label.text = "Pasa el mando"
	_handoff_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_handoff_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_handoff_label.add_theme_font_size_override("font_size", 34)
	vbox.add_child(_handoff_label)

	_handoff_countdown_label = Label.new()
	_handoff_countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_handoff_countdown_label.add_theme_font_size_override("font_size", 26)
	_handoff_countdown_label.modulate = Color(1.0, 0.95, 0.6)
	vbox.add_child(_handoff_countdown_label)

	_handoff_button = Button.new()
	_handoff_button.text = "Listo"
	_handoff_button.custom_minimum_size = Vector2(0, 58)
	_handoff_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_handoff_button.add_theme_font_size_override("font_size", 24)
	_handoff_button.focus_mode = Control.FOCUS_ALL
	_style_answer_button(_handoff_button)
	_handoff_button.pressed.connect(_on_handoff_ready_pressed)
	vbox.add_child(_handoff_button)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_countdown_timer.stop()
		_handoff_timer.stop()
		_handoff_active = false
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
