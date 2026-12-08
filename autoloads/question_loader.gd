extends Node

## Carga preguntas desde JSON (autoload).

const QUESTIONS_PATH := "res://data/questions.json"

var _all_questions: Array[Dictionary] = []
var _loaded: bool = false

func _ready() -> void:
	load_questions()

func load_questions() -> void:
	_all_questions.clear()
	_loaded = false

	if not FileAccess.file_exists(QUESTIONS_PATH):
		push_error("No se encontró el archivo de preguntas: %s" % QUESTIONS_PATH)
		return

	var file := FileAccess.open(QUESTIONS_PATH, FileAccess.READ)
	if file == null:
		push_error("No se pudo abrir el archivo de preguntas: %s" % QUESTIONS_PATH)
		return

	var text := file.get_as_text()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		push_error("El archivo de preguntas debe ser un arreglo JSON.")
		return

	for item in parsed:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var q := _normalize_question(item)
		if not q.is_empty():
			_all_questions.append(q)

	_loaded = true
	print("Preguntas cargadas: %d" % _all_questions.size())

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

	return {
		"question": question_text,
		"options": options,
		"correct_index": correct_index,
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
