extends Control

## Menú principal.

var _mode_button: Button
var _players_button: Button
var _category_button: Button
var _count_button: Button
var _play_button: Button
var _settings_button: Button
var _stats_button: Button
var _quit_button: Button
var _record_label: Label

var _categories: Array[String] = ["Todas"]
var _category_index := 0
var _count_options: Array[int] = [10, 15, 20]
var _count_index := 0
var _player_options: Array[int] = [2, 3, 4]
var _player_index := 0

func _ready() -> void:
	_load_options()
	_build_ui()
	_sync_ui()
	await get_tree().process_frame
	_play_button.grab_focus()

func _load_options() -> void:
	var cats := QuestionLoader.get_categories()
	_categories = ["Todas"]
	for c in cats:
		_categories.append(c)

	_category_index = _categories.find(GameManager.selected_category)
	if _category_index == -1:
		_category_index = 0
		GameManager.selected_category = "Todas"

	_count_index = _count_options.find(GameManager.questions_per_game)
	if _count_index == -1:
		_count_index = 0
		GameManager.questions_per_game = _count_options[_count_index]

	_player_index = _player_options.find(GameManager.player_count)
	if _player_index == -1:
		_player_index = 0
		GameManager.player_count = _player_options[_player_index]

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("1a1f2e")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(660, 0)
	center.add_child(panel)

	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", 28)
	padding.add_theme_constant_override("margin_right", 28)
	padding.add_theme_constant_override("margin_top", 20)
	padding.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(padding)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "QUIZ GAME"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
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

	_mode_button = _make_button("Modo: Solo")
	_mode_button.pressed.connect(_on_mode_pressed)
	vbox.add_child(_mode_button)

	_players_button = _make_button("Jugadores: 2")
	_players_button.pressed.connect(_on_players_pressed)
	vbox.add_child(_players_button)

	_category_button = _make_button("Categoría: Todas")
	_category_button.pressed.connect(_on_category_pressed)
	vbox.add_child(_category_button)

	_count_button = _make_button("Preguntas: 10")
	_count_button.pressed.connect(_on_count_pressed)
	vbox.add_child(_count_button)

	_play_button = _make_button("Jugar")
	_play_button.pressed.connect(_on_play_pressed)
	vbox.add_child(_play_button)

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
	hint.text = "Táctil/D-pad: selecciona una opción. Enter/A: confirmar. Esc/B: salir."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.85, 0.85, 0.9, 0.85)
	vbox.add_child(hint)

	_refresh_focus_neighbors()

func _get_nav_buttons() -> Array[Button]:
	var nav: Array[Button] = [_mode_button]
	if GameManager.game_mode == "multi":
		nav.append(_players_button)
	nav.append(_category_button)
	nav.append(_count_button)
	nav.append(_play_button)
	nav.append(_settings_button)
	nav.append(_stats_button)
	nav.append(_quit_button)
	return nav

func _refresh_focus_neighbors() -> void:
	var nav := _get_nav_buttons()
	for i in range(nav.size()):
		var btn: Button = nav[i]
		var prev: Button = nav[(i - 1 + nav.size()) % nav.size()]
		var next: Button = nav[(i + 1) % nav.size()]
		btn.focus_neighbor_top = prev.get_path()
		btn.focus_neighbor_bottom = next.get_path()

func _sync_ui() -> void:
	_mode_button.text = "Modo: %s" % ("Multijugador" if GameManager.game_mode == "multi" else "Solo")
	_players_button.visible = GameManager.game_mode == "multi"
	_players_button.focus_mode = Control.FOCUS_ALL if GameManager.game_mode == "multi" else Control.FOCUS_NONE
	_players_button.text = "Jugadores: %d" % _player_options[_player_index]
	_category_button.text = "Categoría: %s" % _categories[_category_index]
	if GameManager.game_mode == "multi":
		var per_player := int(ceil(float(_count_options[_count_index]) / float(_player_options[_player_index])))
		_count_button.text = "Preguntas: %d (~%d por jugador)" % [_count_options[_count_index], per_player]
	else:
		_count_button.text = "Preguntas: %d" % _count_options[_count_index]
	_record_label.text = GameManager.get_best_score_text()
	_refresh_focus_neighbors()

func _on_mode_pressed() -> void:
	GameManager.game_mode = "multi" if GameManager.game_mode == "solo" else "solo"
	GameManager.save_data()
	_sync_ui()
	_mode_button.grab_focus()

func _on_players_pressed() -> void:
	_player_index = (_player_index + 1) % _player_options.size()
	GameManager.player_count = _player_options[_player_index]
	GameManager.save_data()
	_sync_ui()

func _on_category_pressed() -> void:
	_category_index = (_category_index + 1) % _categories.size()
	GameManager.selected_category = _categories[_category_index]
	GameManager.save_data()
	_sync_ui()

func _on_count_pressed() -> void:
	_count_index = (_count_index + 1) % _count_options.size()
	GameManager.questions_per_game = _count_options[_count_index]
	GameManager.save_data()
	_sync_ui()

func _on_play_pressed() -> void:
	GameManager.save_data()
	GameManager.start_new_game()
	if GameManager.total_questions == 0:
		_record_label.text = "No hay preguntas para esa categoría."
		return
	get_tree().change_scene_to_file("res://scenes/game.tscn")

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
	btn.custom_minimum_size = Vector2(0, 52)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 22)
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("2a3448")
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
	focus.bg_color = Color("3a5f8a")
	focus.border_color = Color("7ec8ff")
	focus.set_border_width_all(4)
	btn.add_theme_stylebox_override("focus", focus)

	var disabled := normal.duplicate()
	disabled.bg_color = Color("2a3448")
	btn.add_theme_stylebox_override("disabled", disabled)

	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color.WHITE)
	return btn
