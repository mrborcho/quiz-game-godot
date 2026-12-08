extends Control

## Pantalla de ajustes.

var _time_button: Button
var _fullscreen_button: Button
var _update_button: Button
var _status_label: Label
var _back_button: Button

var _time_options: Array[int] = [10, 15, 20, 0]
var _time_index := 1

func _ready() -> void:
	_build_ui()
	_sync_from_manager()
	QuestionLoader.questions_updated.connect(_on_questions_updated)
	await get_tree().process_frame
	_time_button.grab_focus()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("141b26")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var bg2 := ColorRect.new()
	bg2.color = Color(0.3, 0.6, 1.0, 0.05)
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
	padding.add_theme_constant_override("margin_left", 28)
	padding.add_theme_constant_override("margin_right", 28)
	padding.add_theme_constant_override("margin_top", 28)
	padding.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(padding)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	padding.add_child(vbox)

	var title := Label.new()
	title.text = "Ajustes"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color("e8f1ff"))
	vbox.add_child(title)

	var hint := Label.new()
	hint.text = "Usa Enter/A para cambiar una opción."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 16)
	hint.modulate = Color(0.85, 0.85, 0.9, 0.9)
	vbox.add_child(hint)

	_time_button = _make_button("Tiempo por pregunta: 15 s")
	_time_button.pressed.connect(_on_time_pressed)
	vbox.add_child(_time_button)

	_fullscreen_button = _make_button("Pantalla completa: No")
	_fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	vbox.add_child(_fullscreen_button)

	_update_button = _make_button("Actualizar preguntas (Internet)")
	_update_button.pressed.connect(_on_update_pressed)
	vbox.add_child(_update_button)

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.modulate = Color(0.9, 0.95, 1.0, 0.95)
	_status_label.text = "Puedes descargar nuevas preguntas en castellano desde la URL configurada."
	vbox.add_child(_status_label)

	_back_button = _make_button("Volver")
	_back_button.pressed.connect(_on_back_pressed)
	vbox.add_child(_back_button)

	_time_button.focus_neighbor_bottom = _fullscreen_button.get_path()
	_time_button.focus_neighbor_top = _back_button.get_path()
	_fullscreen_button.focus_neighbor_top = _time_button.get_path()
	_fullscreen_button.focus_neighbor_bottom = _update_button.get_path()
	_update_button.focus_neighbor_top = _fullscreen_button.get_path()
	_update_button.focus_neighbor_bottom = _back_button.get_path()
	_back_button.focus_neighbor_top = _update_button.get_path()
	_back_button.focus_neighbor_bottom = _time_button.get_path()

func _sync_from_manager() -> void:
	_time_index = _time_options.find(GameManager.time_per_question)
	if _time_index == -1:
		_time_index = 1
	_update_time_label()
	_update_fullscreen_label()

func _update_time_label() -> void:
	var value: int = int(_time_options[_time_index])
	if value <= 0:
		_time_button.text = "Tiempo por pregunta: Sin tiempo"
	else:
		_time_button.text = "Tiempo por pregunta: %d s" % value

func _update_fullscreen_label() -> void:
	_fullscreen_button.text = "Pantalla completa: %s" % ("Sí" if GameManager.fullscreen else "No")

func _on_time_pressed() -> void:
	_time_index = (_time_index + 1) % _time_options.size()
	GameManager.time_per_question = _time_options[_time_index]
	_update_time_label()
	GameManager.save_data()

func _on_fullscreen_pressed() -> void:
	GameManager.set_fullscreen(not GameManager.fullscreen)
	_update_fullscreen_label()
	await get_tree().process_frame
	_fullscreen_button.grab_focus()

func _on_update_pressed() -> void:
	_status_label.text = "Descargando preguntas..."
	_update_button.disabled = true
	QuestionLoader.update_questions_from_url()

func _on_questions_updated(success: bool, message: String) -> void:
	_update_button.disabled = false
	_status_label.text = message
	if success:
		_status_label.modulate = Color(0.6, 1.0, 0.7)
	else:
		_status_label.modulate = Color(1.0, 0.75, 0.6)
	_update_button.grab_focus()

func _on_back_pressed() -> void:
	GameManager.save_data()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		return
	# Recuperar foco si se pierde (p. ej. tras cambiar pantalla completa)
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null and (event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept")):
		_time_button.grab_focus()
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
	focus.set_border_width_all(4)
	btn.add_theme_stylebox_override("focus", focus)

	var disabled := normal.duplicate()
	disabled.bg_color = Color("2a3448")
	btn.add_theme_stylebox_override("disabled", disabled)

	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	return btn
