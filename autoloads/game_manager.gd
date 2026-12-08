extends Node

## Estado global del juego (autoload).

const SAVE_PATH := "user://save.cfg"
const DEFAULT_QUESTIONS_PER_GAME := 10
const DEFAULT_TIME_PER_QUESTION := 15

var score: int = 0
var current_question_index: int = 0
var questions: Array = []
var total_questions: int = 0
var last_answer_correct: bool = false

# Modo de juego
var game_mode: String = "solo" # "solo" | "multi"
var player_count: int = 2 # 2-4 (solo en modo multi)
var player_names: Array[String] = ["Jugador 1", "Jugador 2", "Jugador 3", "Jugador 4"]
var player_scores: Array[int] = [0, 0, 0, 0]

# Configuración
var selected_category: String = "Todas"
var questions_per_game: int = DEFAULT_QUESTIONS_PER_GAME
var time_per_question: int = DEFAULT_TIME_PER_QUESTION # 0 = sin tiempo
var fullscreen: bool = false

# Estadísticas (modo solo)
var stats: Dictionary = {
	"games_played": 0,
	"best_score": 0,
	"best_total": 0,
	"total_correct": 0,
	"total_answered": 0
}

func _ready() -> void:
	load_data()
	apply_fullscreen()

func start_new_game() -> void:
	score = 0
	current_question_index = 0
	last_answer_correct = false
	player_scores = [0, 0, 0, 0]
	questions = QuestionLoader.get_random_questions(questions_per_game, selected_category)
	total_questions = questions.size()

func get_current_question() -> Dictionary:
	if current_question_index >= 0 and current_question_index < questions.size():
		return questions[current_question_index]
	return {}

func get_current_player_index() -> int:
	if game_mode == "multi":
		return current_question_index % maxi(player_count, 2)
	return 0

func get_current_player_name() -> String:
	var idx := get_current_player_index()
	if idx >= 0 and idx < player_names.size():
		return player_names[idx]
	return "Jugador"

func submit_answer(selected_index: int) -> bool:
	var q := get_current_question()
	if q.is_empty():
		return false
	var correct_index := int(q.get("correct_index", -1))
	last_answer_correct = selected_index == correct_index
	if last_answer_correct:
		score += 1
		var pidx := get_current_player_index()
		if pidx >= 0 and pidx < player_scores.size():
			player_scores[pidx] += 1
	current_question_index += 1
	return last_answer_correct

func is_game_over() -> bool:
	return current_question_index >= total_questions

func get_progress_text() -> String:
	var current := mini(current_question_index + 1, maxi(total_questions, 1))
	return "Pregunta %d / %d" % [current, total_questions]

func get_score_text() -> String:
	if game_mode == "multi":
		var parts: Array[String] = []
		for i in range(clampi(player_count, 2, 4)):
			parts.append("%s: %d" % [player_names[i], player_scores[i]])
		return " | ".join(parts)
	return "Puntos: %d" % score

func get_result_text() -> String:
	if game_mode == "multi":
		var parts: Array[String] = []
		for i in range(clampi(player_count, 2, 4)):
			parts.append("%s: %d" % [player_names[i], player_scores[i]])
		return "  -  ".join(parts)
	return "Acertaste %d de %d" % [score, total_questions]

func get_category_text() -> String:
	var q := get_current_question()
	if q.is_empty():
		return ""
	return str(q.get("category", "General"))

func record_game_result() -> void:
	# Guardamos estadísticas solo para modo solo.
	if game_mode != "solo":
		return
	stats["games_played"] = int(stats.get("games_played", 0)) + 1
	stats["total_correct"] = int(stats.get("total_correct", 0)) + score
	stats["total_answered"] = int(stats.get("total_answered", 0)) + total_questions
	var best_score := int(stats.get("best_score", 0))
	var best_total := int(stats.get("best_total", 0))
	# Nuevo récord si mejor porcentaje, o mismo porcentaje con más preguntas.
	var is_better := false
	if total_questions > 0:
		if best_total <= 0:
			is_better = true
		else:
			var current_ratio := float(score) / float(total_questions)
			var best_ratio := float(best_score) / float(best_total)
			if current_ratio > best_ratio:
				is_better = true
			elif is_equal_approx(current_ratio, best_ratio) and score > best_score:
				is_better = true
	if is_better:
		stats["best_score"] = score
		stats["best_total"] = total_questions
	save_data()

func get_best_score_text() -> String:
	var best_score := int(stats.get("best_score", 0))
	var best_total := int(stats.get("best_total", 0))
	if best_total <= 0:
		return "Sin récord todavía"
	return "Récord: %d / %d" % [best_score, best_total]

func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "selected_category", selected_category)
	cfg.set_value("settings", "questions_per_game", questions_per_game)
	cfg.set_value("settings", "time_per_question", time_per_question)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.set_value("settings", "game_mode", game_mode)
	cfg.set_value("settings", "player_count", player_count)

	cfg.set_value("stats", "games_played", int(stats.get("games_played", 0)))
	cfg.set_value("stats", "best_score", int(stats.get("best_score", 0)))
	cfg.set_value("stats", "best_total", int(stats.get("best_total", 0)))
	cfg.set_value("stats", "total_correct", int(stats.get("total_correct", 0)))
	cfg.set_value("stats", "total_answered", int(stats.get("total_answered", 0)))

	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("No se pudo guardar la configuración: %s" % err)

func load_data() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err != OK:
		return # No hay guardado aún

	selected_category = str(cfg.get_value("settings", "selected_category", selected_category))
	questions_per_game = int(cfg.get_value("settings", "questions_per_game", questions_per_game))
	time_per_question = int(cfg.get_value("settings", "time_per_question", time_per_question))
	fullscreen = bool(cfg.get_value("settings", "fullscreen", fullscreen))
	game_mode = str(cfg.get_value("settings", "game_mode", game_mode))
	if game_mode == "versus2":
		game_mode = "multi"
		player_count = 2
	if game_mode != "solo" and game_mode != "multi":
		game_mode = "solo"
	player_count = int(cfg.get_value("settings", "player_count", player_count))
	player_count = clampi(player_count, 2, 4)

	stats["games_played"] = int(cfg.get_value("stats", "games_played", 0))
	stats["best_score"] = int(cfg.get_value("stats", "best_score", 0))
	stats["best_total"] = int(cfg.get_value("stats", "best_total", 0))
	stats["total_correct"] = int(cfg.get_value("stats", "total_correct", 0))
	stats["total_answered"] = int(cfg.get_value("stats", "total_answered", 0))

func apply_fullscreen() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func set_fullscreen(value: bool) -> void:
	fullscreen = value
	apply_fullscreen()
	save_data()

func reset_stats() -> void:
	stats = {
		"games_played": 0,
		"best_score": 0,
		"best_total": 0,
		"total_correct": 0,
		"total_answered": 0
	}
	save_data()
