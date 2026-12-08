extends Node

## Carga preguntas desde JSON (autoload).

const QUESTIONS_PATH := "res://data/questions.json"
const USER_QUESTIONS_PATH := "user://questions.json"
const DEFAULT_REMOTE_URL := "https://mrborcho.github.io/quiz-game-godot/questions.json"
const PACK_BASE_URL := "https://mrborcho.github.io/quiz-game-godot/packs/"

signal questions_updated(success: bool, message: String)

var _all_questions: Array[Dictionary] = []
var _loaded: bool = false
var _http: HTTPRequest
var remote_url: String = DEFAULT_REMOTE_URL
var _pending_mode: String = "replace" # replace | merge

var packs: Array[Dictionary] = [
	{"id": "general", "name": "General (586)", "file": "general.json"},
	{"id": "geografia", "name": "Geografía", "file": "geografia.json"},
	{"id": "historia", "name": "Historia", "file": "historia.json"},
	{"id": "ciencia", "name": "Ciencia y Naturaleza", "file": "ciencia.json"},
	{"id": "arte-literatura", "name": "Arte y Literatura", "file": "arte-literatura.json"},
	{"id": "deportes", "name": "Deportes y Ocio", "file": "deportes.json"},
	{"id": "entretenimiento", "name": "Entretenimiento", "file": "entretenimiento.json"},
	{"id": "videojuegos", "name": "Videojuegos", "file": "videojuegos.json"}
]

func _ready() -> void:
	_http = HTTPRequest.new()
	_http.timeout = 20.0
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)
	load_questions()

func load_questions() -> void:
	_all_questions.clear()
	_loaded = false

	# Prioridad: preguntas descargadas por el usuario (user://), luego las del juego (res://)
	var path := QUESTIONS_PATH
	if FileAccess.file_exists(USER_QUESTIONS_PATH):
		path = USER_QUESTIONS_PATH

	if not FileAccess.file_exists(path):
		push_error("No se encontró el archivo de preguntas: %s" % path)
		return

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("No se pudo abrir el archivo de preguntas: %s" % path)
		return

	var text := file.get_as_text()
	if not _load_from_text(text):
		# Si el archivo de usuario está dañado, intentar con el local
		if path == USER_QUESTIONS_PATH:
			push_warning("El archivo descargado está dañado. Cargando preguntas locales.")
			var local_file := FileAccess.open(QUESTIONS_PATH, FileAccess.READ)
			if local_file:
				_load_from_text(local_file.get_as_text())
		return

	_loaded = true
	print("Preguntas cargadas: %d (%s)" % [_all_questions.size(), path])

func _load_from_text(text: String) -> bool:
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		push_error("El archivo de preguntas debe ser un arreglo JSON.")
		return false

	var loaded: Array[Dictionary] = []
	for item in parsed:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var q := _normalize_question(item)
		if not q.is_empty():
			loaded.append(q)

	if loaded.is_empty():
		push_error("No se cargaron preguntas válidas.")
		return false

	_all_questions = loaded
	_loaded = true
	return true

func _normalize_question(item: Dictionary) -> Dictionary:
	var question_text := str(item.get("question", "")).strip_edges()
	var options_raw = item.get("options", [])
	var correct_index := int(item.get("correct_index", -1))

	if question_text.is_empty() or typeof(options_raw) != TYPE_ARRAY:
		return {}
	if options_raw.size() < 2:
		return {}

	var options: Array[String] = []
	for opt in options_raw:
		options.append(str(opt))

	if correct_index < 0 or correct_index >= options.size():
		return {}

	# Mezclar las opciones en cada carga para que la respuesta correcta
	# no aparezca siempre en la misma posición. Se conserva el índice
	# original de la opción correcta durante la mezcla.
	var indexed_options: Array = []
	for i in range(options.size()):
		indexed_options.append([options[i], i])
	indexed_options.shuffle()

	var shuffled_options: Array[String] = []
	var new_correct_index := -1
	for i in range(indexed_options.size()):
		shuffled_options.append(str(indexed_options[i][0]))
		if int(indexed_options[i][1]) == correct_index:
			new_correct_index = i

	return {
		"question": question_text,
		"options": shuffled_options,
		"correct_index": new_correct_index,
		"category": str(item.get("category", "General"))
	}

func get_random_questions(count: int, category: String = "Todas") -> Array:
	if not _loaded:
		load_questions()
	if _all_questions.is_empty():
		return []

	var pool: Array[Dictionary] = []
	for q in _all_questions:
		if category == "Todas" or str(q.get("category", "")) == category:
			pool.append(q)

	# Si la categoría no tiene suficientes, no fallamos: devolvemos las que haya.
	if pool.is_empty() and category != "Todas":
		pool = _all_questions.duplicate()

	pool.shuffle()
	var n := mini(count, pool.size())
	return pool.slice(0, n)

func get_all_questions() -> Array[Dictionary]:
	return _all_questions.duplicate()

func get_question_count(category: String = "Todas") -> int:
	var count := 0
	for q in _all_questions:
		if category == "Todas" or str(q.get("category", "")) == category:
			count += 1
	return count

func get_categories() -> Array[String]:
	var seen := {}
	var categories: Array[String] = []
	for q in _all_questions:
		var cat := str(q.get("category", "General"))
		if not seen.has(cat):
			seen[cat] = true
			categories.append(cat)
	categories.sort()
	return categories

func get_pack_url(pack_id: String) -> String:
	for p in packs:
		if str(p.get("id", "")) == pack_id:
			return PACK_BASE_URL + str(p.get("file", ""))
	return remote_url

func update_questions_from_url(url: String = "", mode: String = "replace") -> void:
	var target_url := url.strip_edges()
	if target_url.is_empty():
		target_url = remote_url
	_pending_mode = mode
	if target_url.is_empty():
		questions_updated.emit(false, "No hay URL configurada.")
		return
	if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		questions_updated.emit(false, "Ya hay una descarga en curso.")
		return

	var err := _http.request(target_url)
	if err != OK:
		questions_updated.emit(false, "No se pudo iniciar la descarga (error %d)." % err)

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		questions_updated.emit(false, "No se pudo conectar (sin Internet o error de red).")
		return
	if response_code != 200:
		questions_updated.emit(false, "Error al descargar (HTTP %d)." % response_code)
		return

	var text := body.get_string_from_utf8()
	var incoming: Array[Dictionary] = []
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		questions_updated.emit(false, "El archivo descargado no es un JSON válido.")
		return

	for item in parsed:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var q := _normalize_question(item)
		if not q.is_empty():
			incoming.append(q)

	if incoming.is_empty():
		questions_updated.emit(false, "El archivo descargado no tiene preguntas válidas.")
		return

	var final_questions: Array[Dictionary] = []
	if _pending_mode == "merge":
		final_questions = _merge_questions(_all_questions, incoming)
	else:
		final_questions = incoming

	var file := FileAccess.open(USER_QUESTIONS_PATH, FileAccess.WRITE)
	if file == null:
		questions_updated.emit(false, "No se pudo guardar el archivo descargado.")
		return
	file.store_string(JSON.stringify(final_questions, "\t", false))
	file.close()

	_all_questions = final_questions
	_loaded = true
	var action := "añadidas" if _pending_mode == "merge" else "actualizadas"
	questions_updated.emit(true, "Preguntas %s: %d preguntas en total." % [action, final_questions.size()])

func _merge_questions(base: Array[Dictionary], incoming: Array[Dictionary]) -> Array[Dictionary]:
	var merged: Array[Dictionary] = []
	var seen := {}
	for q in base:
		var key := _question_key(q)
		if not seen.has(key):
			seen[key] = true
			merged.append(q)
	for q in incoming:
		var key := _question_key(q)
		if not seen.has(key):
			seen[key] = true
			merged.append(q)
	return merged

func _question_key(q: Dictionary) -> String:
	return str(q.get("question", "")).strip_edges().to_lower()
