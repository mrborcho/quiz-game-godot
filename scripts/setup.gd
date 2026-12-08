extends Control

## Configuración de partida.

var _mode_button: Button
var _players_button: Button
var _solo_mode_button: Button
var _category_button: Button
var _count_button: Button
var _back_button: Button

var _categories: Array[String] = ["Todas"]
var _category_index := 0
var _count_options: Array[int] = [10, 15, 20]
var _count_index := 0
var _player_options: Array[int] = [2, 3, 4]
var _player_index := 0
var _solo_modes := [
	{"id": "classic", "label": "Clásico"},
	{"id": "survival", "label": "Supervivencia"},
	{"id": "timeattack", "label": "Contrarreloj 60 s"},
	{"id": "streak", "label": "Racha"}
]
var _solo_mode_index := 0

func _ready() -> void:
	_load_options()
	_build_ui()
	_sync_ui()
	await get_tree().process_frame
	_mode_button.grab_focus()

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

	_solo_mode_index = 0
	for i in range(_solo_modes.size()):
		if str(_solo_modes[i]["id"]) == GameManager.solo_mode:
			_solo_mode_index = i
			break
	GameManager.solo_mode = str(_solo_modes[_solo_mode_index]["id"])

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
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 30)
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
	panel.custom_minimum_size = Vector2(680, 0)
	center.add_child(panel)

	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", 28)
	padding.add_theme_constant_override("margin_right", 28)
	padding.add_theme_constant_override("margin_top", 24)
	padding.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(padding)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "Configurar partida"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color("e8f1ff"))
	vbox.add_child(title)

	var hint := Label.new()
	hint.text = "Cambia las opciones con Enter/A. Volver con Esc/B."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 16)
	hint.modulate = Color(0.85, 0.9, 1.0, 0.9)
	vbox.add_child(hint)

	_mode_button = _make_button("Modo: Solo")
	_mode_button.pressed.connect(_on_mode_pressed)
	vbox.add_child(_mode_button)

	_players_button = _make_button("Jugadores: 2")
	_players_button.pressed.connect(_on_players_pressed)
	vbox.add_child(_players_button)

	_solo_mode_button = _make_button("Partida: Clásico")
	_solo_mode_button.pressed.connect(_on_solo_mode_pressed)
	vbox.add_child(_solo_mode_button)

	_category_button = _make_button("Categoría: Todas")
	_category_button.pressed.connect(_on_category_pressed)
	vbox.add_child(_category_button)

	_count_button = _make_button("Preguntas: 10")
	_count_button.pressed.connect(_on_count_pressed)
	vbox.add_child(_count_button)

	_back_button = _make_button("Volver")
	_back_button.pressed.connect(_on_back_pressed)
	vbox.add_child(_back_button)

	_refresh_focus_neighbors()

func _get_nav_buttons() -> Array[Button]:
	var nav: Array[Button] = [_mode_button]
	if GameManager.game_mode == "multi":
		nav.append(_players_button)
	else:
		nav.append(_solo_mode_button)
	nav.append(_category_button)
	nav.append(_count_button)
	nav.append(_back_button)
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
	_solo_mode_button.visible = GameManager.game_mode == "solo"
	_solo_mode_button.focus_mode = Control.FOCUS_ALL if GameManager.game_mode == "solo" else Control.FOCUS_NONE
	_solo_mode_button.text = "Partida: %s" % str(_solo_modes[_solo_mode_index]["label"])
	_players_button.text = "Jugadores: %d" % _player_options[_player_index]
	_category_button.text = "Categoría/Paquete: %s" % _categories[_category_index]
	if GameManager.game_mode == "multi":
		var per_player := int(ceil(float(_count_options[_count_index]) / float(_player_options[_player_index])))
		_count_button.text = "Preguntas: %d (~%d por jugador)" % [_count_options[_count_index], per_player]
	else:
		if GameManager.solo_mode == "timeattack":
			_count_button.text = "Preguntas: (modo 60 s)"
		elif GameManager.solo_mode == "survival":
			_count_button.text = "Preguntas: hasta fallar"
		else:
			_count_button.text = "Preguntas: %d" % _count_options[_count_index]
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

func _on_solo_mode_pressed() -> void:
	_solo_mode_index = (_solo_mode_index + 1) % _solo_modes.size()
	GameManager.solo_mode = str(_solo_modes[_solo_mode_index]["id"])
	GameManager.save_data()
	_sync_ui()

func _on_category_pressed() -> void:
	_category_index = (_category_index + 1) % _categories.size()
	GameManager.selected_category = _categories[_category_index]
	GameManager.save_data()
	_sync_ui()

func _on_count_pressed() -> void:
	if GameManager.game_mode == "solo" and (GameManager.solo_mode == "survival" or GameManager.solo_mode == "timeattack"):
		return
	_count_index = (_count_index + 1) % _count_options.size()
	GameManager.questions_per_game = _count_options[_count_index]
	GameManager.save_data()
	_sync_ui()

func _on_back_pressed() -> void:
	GameManager.save_data()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null and (event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept")):
		_mode_button.grab_focus()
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
