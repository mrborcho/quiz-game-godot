extends Control

## Menú principal.

var _profile_button: Button
var _play_button: Button
var _setup_button: Button
var _settings_button: Button
var _stats_button: Button
var _quit_button: Button
var _record_label: Label
var _summary_label: Label

func _ready() -> void:
	_build_ui()
	_sync_ui()
	await get_tree().process_frame
	_play_button.grab_focus()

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
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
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
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)

	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", 28)
	padding.add_theme_constant_override("margin_right", 28)
	padding.add_theme_constant_override("margin_top", 22)
	padding.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(padding)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "QUIZ GAME"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 50)
	title.add_theme_color_override("font_color", Color("e8f1ff"))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Preguntas y respuestas en castellano"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 20)
	vbox.add_child(subtitle)

	_record_label = Label.new()
	_record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_record_label.add_theme_font_size_override("font_size", 16)
	_record_label.modulate = Color(0.9, 0.9, 0.7)
	vbox.add_child(_record_label)

	_summary_label = Label.new()
	_summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.add_theme_font_size_override("font_size", 15)
	_summary_label.modulate = Color(0.8, 0.9, 1.0, 0.9)
	vbox.add_child(_summary_label)

	_profile_button = _make_button("Perfil: Perfil 1")
	_profile_button.pressed.connect(_on_profile_pressed)
	vbox.add_child(_profile_button)

	_play_button = _make_button("Jugar")
	_play_button.pressed.connect(_on_play_pressed)
	vbox.add_child(_play_button)

	_setup_button = _make_button("Configurar partida")
	_setup_button.pressed.connect(_on_setup_pressed)
	vbox.add_child(_setup_button)

	_settings_button = _make_button("Ajustes")
	_settings_button.pressed.connect(_on_settings_pressed)
	vbox.add_child(_settings_button)

	_stats_button = _make_button("Estadísticas")
	_stats_button.pressed.connect(_on_stats_pressed)
	vbox.add_child(_stats_button)

	_quit_button = _make_button("Salir")
	_quit_button.pressed.connect(_on_quit_pressed)
	vbox.add_child(_quit_button)

	var hint := Label.new()
	hint.text = "Táctil/D-pad: navegar | Enter/A: confirmar | Esc/B: salir"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.85, 0.85, 0.9, 0.85)
	vbox.add_child(hint)

	var nav: Array[Button] = [_profile_button, _play_button, _setup_button, _settings_button, _stats_button, _quit_button]
	for i in range(nav.size()):
		var btn: Button = nav[i]
		var prev: Button = nav[(i - 1 + nav.size()) % nav.size()]
		var next: Button = nav[(i + 1) % nav.size()]
		btn.focus_neighbor_top = prev.get_path()
		btn.focus_neighbor_bottom = next.get_path()

func _sync_ui() -> void:
	_profile_button.text = "Perfil: %s" % GameManager.get_current_profile_name()
	_record_label.text = GameManager.get_best_score_text()
	_summary_label.text = _build_summary()

func _build_summary() -> String:
	var mode_text := "1 jugador"
	if GameManager.game_mode == "multi":
		mode_text = "Multijugador (%d)" % GameManager.player_count
	var partida := "Clásico"
	if GameManager.game_mode == "solo":
		match GameManager.solo_mode:
			"survival":
				partida = "Supervivencia"
			"timeattack":
				partida = "Contrarreloj 60 s"
			"streak":
				partida = "Racha"
			_:
				partida = "Clásico"
		return "%s · %s · %s · %d preguntas" % [mode_text, partida, GameManager.selected_category, GameManager.questions_per_game]
	return "%s · %s · %d preguntas" % [mode_text, GameManager.selected_category, GameManager.questions_per_game]

func _on_profile_pressed() -> void:
	var next := (GameManager.current_profile_index + 1) % GameManager.profiles.size()
	GameManager.set_current_profile(next)
	_sync_ui()

func _on_play_pressed() -> void:
	GameManager.save_data()
	GameManager.start_new_game()
	if GameManager.total_questions == 0:
		_record_label.text = "No hay preguntas para esa categoría."
		return
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_setup_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/setup.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_stats_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/stats.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null and (event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept")):
		_play_button.grab_focus()
		get_viewport().set_input_as_handled()

func _make_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 56)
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
	btn.add_theme_stylebox_override("disabled", disabled)

	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color.WHITE)
	return btn
