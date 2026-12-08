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
var solo_mode: String = "classic" # "classic" | "survival" | "timeattack" | "streak" | "practice"
var player_count: int = 2 # 2-4 (solo en modo multi)
var player_names: Array[String] = ["Jugador 1", "Jugador 2", "Jugador 3", "Jugador 4"]
var player_scores: Array[int] = [0, 0, 0, 0]
var streak: int = 0
var best_streak: int = 0
var time_attack_seconds: int = 60
var time_attack_left: int = 60

# Configuración
var selected_category: String = "Todas"
var questions_per_game: int = DEFAULT_QUESTIONS_PER_GAME
var time_per_question: int = DEFAULT_TIME_PER_QUESTION # 0 = sin tiempo
var fullscreen: bool = false
var ui_scale: String = "normal" # normal | large | xlarge
var sound_enabled: bool = true
var high_contrast: bool = false
var animations_enabled: bool = true

# Perfiles y estadísticas (modo solo)
var profiles: Array[String] = ["Perfil 1", "Perfil 2", "Perfil 3"]
var current_profile_index: int = 0
var stats: Dictionary = {
	"games_played": 0,
	"best_score": 0,
	"best_total": 0,
	"total_correct": 0,
	"total_answered": 0,
	"category_stats": {}
}

var achievements: Dictionary = {}
var played_categories: Array[String] = []

func get_achievement_defs() -> Array[Dictionary]:
	return [
		{"id":"first_game","name":"Primer paso","desc":"Juega tu primera partida"},
		{"id":"perfect","name":"Perfecto","desc":"Termina una partida clásica con todo correcto"},
		{"id":"streak5","name":"Racha x5","desc":"Consigue una racha de 5 en modo Racha"},
		{"id":"correct100","name":"Sabelotodo","desc":"Acumula 100 aciertos"},
		{"id":"explorer","name":"Explorador","desc":"Juega partidas en 5 categorías distintas"},
		{"id":"survivor","name":"Superviviente","desc":"Consigue 10 aciertos en Supervivencia"},
		{"id":"speed","name":"Velocista","desc":"Consigue 10 aciertos en Contrarreloj"},
		{"id":"party","name":"En compañía","desc":"Termina una partida multijugador"}
	]

func _ready() -> void:
	load_data()
	apply_fullscreen()
	apply_ui_scale()

func start_new_game() -> void:
	score = 0
	current_question_index = 0
	last_answer_correct = false
	player_scores = [0, 0, 0, 0]
	streak = 0
	best_streak = 0
	time_attack_left = time_attack_seconds
	var count := questions_per_game
	if game_mode == "solo" and solo_mode == "survival":
		count = maxi(QuestionLoader.get_question_count(selected_category), 50)
	elif game_mode == "solo" and solo_mode == "timeattack":
		count = maxi(QuestionLoader.get_question_count(selected_category), 50)
	questions = QuestionLoader.get_random_questions(count, selected_category)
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
		var points := 1
		if game_mode == "solo" and solo_mode == "streak":
			streak += 1
			best_streak = maxi(best_streak, streak)
			if streak >= 5:
				points = 3
			elif streak >= 3:
				points = 2
		score += points
		var pidx := get_current_player_index()
		if pidx >= 0 and pidx < player_scores.size():
			player_scores[pidx] += points
	else:
		if game_mode == "solo" and solo_mode == "streak":
			streak = 0
	_record_category_answer(str(q.get("category", "General")), last_answer_correct)
	current_question_index += 1
	return last_answer_correct

func _record_category_answer(category: String, was_correct: bool) -> void:
	if game_mode != "solo" or solo_mode == "practice":
		return
	if not stats.has("category_stats") or typeof(stats["category_stats"]) != TYPE_DICTIONARY:
		stats["category_stats"] = {}
	var cs: Dictionary = stats["category_stats"]
	var entry: Dictionary = {}
	if cs.has(category) and typeof(cs[category]) == TYPE_DICTIONARY:
		entry = cs[category]
	entry["answered"] = int(entry.get("answered", 0)) + 1
	entry["correct"] = int(entry.get("correct", 0)) + (1 if was_correct else 0)
	cs[category] = entry
	stats["category_stats"] = cs

func is_game_over() -> bool:
	if game_mode == "solo" and solo_mode == "survival":
		# Termina si falló la última o se acabaron preguntas
		if current_question_index > 0 and not last_answer_correct:
			return true
		return current_question_index >= total_questions
	if game_mode == "solo" and solo_mode == "timeattack":
		return time_attack_left <= 0 or current_question_index >= total_questions
	return current_question_index >= total_questions

func get_progress_text() -> String:
	if game_mode == "solo" and solo_mode == "survival":
		return "Pregunta %d" % (current_question_index + 1)
	if game_mode == "solo" and solo_mode == "timeattack":
		return "Aciertos: %d" % score
	var current := mini(current_question_index + 1, maxi(total_questions, 1))
	return "Pregunta %d / %d" % [current, total_questions]

func get_score_text() -> String:
	if game_mode == "multi":
		var parts: Array[String] = []
		for i in range(clampi(player_count, 2, 4)):
			parts.append("%s: %d" % [player_names[i], player_scores[i]])
		return " | ".join(parts)
	if solo_mode == "streak":
		return "Puntos: %d | Racha: %d" % [score, streak]
	return "Puntos: %d" % score

func get_result_text() -> String:
	if game_mode == "multi":
		var parts: Array[String] = []
		for i in range(clampi(player_count, 2, 4)):
			parts.append("%s: %d" % [player_names[i], player_scores[i]])
		return "  -  ".join(parts)
	if solo_mode == "survival":
		return "Sobreviviste %d preguntas" % score
	if solo_mode == "timeattack":
		return "Aciertos en 60 s: %d" % score
	if solo_mode == "streak":
		return "Puntos: %d (mejor racha: %d)" % [score, best_streak]
	if solo_mode == "practice":
		return "Práctica: %d correctas de %d" % [score, current_question_index]
	return "Acertaste %d de %d" % [score, total_questions]

func get_category_text() -> String:
	var q := get_current_question()
	if q.is_empty():
		return ""
	return str(q.get("category", "General"))

func record_game_result() -> void:
	# Logros / seguimiento
	if game_mode == "multi":
		_unlock_achievement("party")
		save_data()
		return
	if game_mode == "solo" and solo_mode == "practice":
		return
	# modo solo
	if selected_category != "" and not played_categories.has(selected_category):
		played_categories.append(selected_category)
	_unlock_achievement("first_game")
	if total_questions > 0 and score == total_questions and solo_mode == "classic":
		_unlock_achievement("perfect")
	if solo_mode == "streak" and best_streak >= 5:
		_unlock_achievement("streak5")
	if solo_mode == "survival" and score >= 10:
		_unlock_achievement("survivor")
	if solo_mode == "timeattack" and score >= 10:
		_unlock_achievement("speed")
	if played_categories.size() >= 5:
		_unlock_achievement("explorer")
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
	if int(stats.get("total_correct", 0)) >= 100:
		_unlock_achievement("correct100")
	save_data()

func get_current_profile_name() -> String:
	if current_profile_index >= 0 and current_profile_index < profiles.size():
		return profiles[current_profile_index]
	return "Perfil 1"

func get_best_score_text() -> String:
	var best_score := int(stats.get("best_score", 0))
	var best_total := int(stats.get("best_total", 0))
	if best_total <= 0:
		return "%s: sin récord" % get_current_profile_name()
	return "%s · Récord: %d / %d" % [get_current_profile_name(), best_score, best_total]

func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "selected_category", selected_category)
	cfg.set_value("settings", "questions_per_game", questions_per_game)
	cfg.set_value("settings", "time_per_question", time_per_question)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.set_value("settings", "ui_scale", ui_scale)
	cfg.set_value("settings", "sound_enabled", sound_enabled)
	cfg.set_value("settings", "high_contrast", high_contrast)
	cfg.set_value("settings", "animations_enabled", animations_enabled)
	cfg.set_value("settings", "game_mode", game_mode)
	cfg.set_value("settings", "solo_mode", solo_mode)
	cfg.set_value("settings", "player_count", player_count)
	cfg.set_value("settings", "current_profile_index", current_profile_index)

	_save_profile_stats(cfg, current_profile_index, stats)
	# conservar compatibilidad antigua si existía
	cfg.set_value("stats", "games_played", int(stats.get("games_played", 0)))
	cfg.set_value("stats", "best_score", int(stats.get("best_score", 0)))
	cfg.set_value("stats", "best_total", int(stats.get("best_total", 0)))
	cfg.set_value("stats", "total_correct", int(stats.get("total_correct", 0)))
	cfg.set_value("stats", "total_answered", int(stats.get("total_answered", 0)))

	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("No se pudo guardar la configuración: %s" % err)

func _profile_section(index: int) -> String:
	return "stats_p%d" % (index + 1)

func _save_profile_stats(cfg: ConfigFile, index: int, data: Dictionary) -> void:
	var section := _profile_section(index)
	cfg.set_value(section, "games_played", int(data.get("games_played", 0)))
	cfg.set_value(section, "best_score", int(data.get("best_score", 0)))
	cfg.set_value(section, "best_total", int(data.get("best_total", 0)))
	cfg.set_value(section, "total_correct", int(data.get("total_correct", 0)))
	cfg.set_value(section, "total_answered", int(data.get("total_answered", 0)))
	cfg.set_value(section, "achievements", achievements)
	cfg.set_value(section, "played_categories", played_categories)
	cfg.set_value(section, "category_stats", stats.get("category_stats", {}))

func _load_profile_stats(cfg: ConfigFile, index: int) -> Dictionary:
	var section := _profile_section(index)
	# compatibilidad: si no existe sección de perfil, usar stats antiguas para perfil 1
	var base := {
		"games_played": 0,
		"best_score": 0,
		"best_total": 0,
		"total_correct": 0,
		"total_answered": 0
	}
	if not cfg.has_section(section) and index == 0:
		base = {
			"games_played": int(cfg.get_value("stats", "games_played", 0)),
			"best_score": int(cfg.get_value("stats", "best_score", 0)),
			"best_total": int(cfg.get_value("stats", "best_total", 0)),
			"total_correct": int(cfg.get_value("stats", "total_correct", 0)),
			"total_answered": int(cfg.get_value("stats", "total_answered", 0))
		}
	else:
		base = {
			"games_played": int(cfg.get_value(section, "games_played", 0)),
			"best_score": int(cfg.get_value(section, "best_score", 0)),
			"best_total": int(cfg.get_value(section, "best_total", 0)),
			"total_correct": int(cfg.get_value(section, "total_correct", 0)),
			"total_answered": int(cfg.get_value(section, "total_answered", 0))
		}
	var loaded_ach = cfg.get_value(section, "achievements", {})
	achievements = loaded_ach if typeof(loaded_ach) == TYPE_DICTIONARY else {}
	var loaded_cats = cfg.get_value(section, "played_categories", [])
	played_categories = []
	if typeof(loaded_cats) == TYPE_ARRAY:
		for c in loaded_cats:
			played_categories.append(str(c))
	var loaded_cs = cfg.get_value(section, "category_stats", {})
	if typeof(loaded_cs) == TYPE_DICTIONARY:
		base["category_stats"] = loaded_cs
	else:
		base["category_stats"] = {}
	return base

func load_data() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err != OK:
		return # No hay guardado aún

	selected_category = str(cfg.get_value("settings", "selected_category", selected_category))
	questions_per_game = int(cfg.get_value("settings", "questions_per_game", questions_per_game))
	time_per_question = int(cfg.get_value("settings", "time_per_question", time_per_question))
	fullscreen = bool(cfg.get_value("settings", "fullscreen", fullscreen))
	ui_scale = str(cfg.get_value("settings", "ui_scale", ui_scale))
	if not ["normal", "large", "xlarge"].has(ui_scale):
		ui_scale = "normal"
	sound_enabled = bool(cfg.get_value("settings", "sound_enabled", sound_enabled))
	high_contrast = bool(cfg.get_value("settings", "high_contrast", high_contrast))
	animations_enabled = bool(cfg.get_value("settings", "animations_enabled", animations_enabled))
	game_mode = str(cfg.get_value("settings", "game_mode", game_mode))
	if game_mode == "versus2":
		game_mode = "multi"
		player_count = 2
	if game_mode != "solo" and game_mode != "multi":
		game_mode = "solo"
	solo_mode = str(cfg.get_value("settings", "solo_mode", solo_mode))
	if not ["classic", "survival", "timeattack", "streak", "practice"].has(solo_mode):
		solo_mode = "classic"
	player_count = int(cfg.get_value("settings", "player_count", player_count))
	player_count = clampi(player_count, 2, 4)
	current_profile_index = clampi(int(cfg.get_value("settings", "current_profile_index", current_profile_index)), 0, profiles.size() - 1)
	stats = _load_profile_stats(cfg, current_profile_index)

func apply_fullscreen() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func apply_ui_scale() -> void:
	var factor := 1.0
	if ui_scale == "large":
		factor = 1.1
	elif ui_scale == "xlarge":
		factor = 1.2
	var window := get_tree().root
	if window:
		window.content_scale_factor = factor

func set_ui_scale(value: String) -> void:
	ui_scale = value if value in ["normal", "large", "xlarge"] else "normal"
	apply_ui_scale()
	save_data()

func set_sound_enabled(value: bool) -> void:
	sound_enabled = value
	save_data()

func set_high_contrast(value: bool) -> void:
	high_contrast = value
	save_data()

func set_animations_enabled(value: bool) -> void:
	animations_enabled = value
	save_data()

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
		"total_answered": 0,
		"category_stats": {}
	}
	achievements = {}
	played_categories = []
	save_data()

func _unlock_achievement(id: String) -> void:
	if not achievements.has(id):
		achievements[id] = true

func is_achievement_unlocked(id: String) -> bool:
	return bool(achievements.get(id, false))

func get_unlocked_achievements_count() -> int:
	var count := 0
	for d in get_achievement_defs():
		if is_achievement_unlocked(str(d.get("id", ""))):
			count += 1
	return count

func set_current_profile(index: int) -> void:
	current_profile_index = clampi(index, 0, profiles.size() - 1)
	# recargar stats del perfil desde disco
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		stats = _load_profile_stats(cfg, current_profile_index)
	else:
		stats = {"games_played":0,"best_score":0,"best_total":0,"total_correct":0,"total_answered":0}
		achievements = {}
		played_categories = []
	save_data()
