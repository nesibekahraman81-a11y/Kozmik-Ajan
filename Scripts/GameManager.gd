# Autoload: skor, ölüm ve süre istatistiklerini tutar, sahneleri açar.
extends Node

const MAIN_MENU := "res://Scenes/UI/MainMenu.tscn"
const FIRST_SCENE := "res://Scenes/UI/Intro.tscn"

var score := 0
var total_crystals := 0
var deaths := 0
var play_time := 0.0

# Bölüm yeniden başlatılınca kristal sayıları bu değerlere döner.
var _score_at_level_start := 0
var _total_at_level_start := 0


func add_score() -> void:
	score += 1


func start_new_game() -> void:
	score = 0
	total_crystals = 0
	deaths = 0
	play_time = 0.0
	go_to(FIRST_SCENE)


# Her bölümün arayüzü hazır olduğunda çağrılır.
func register_level(crystal_count: int) -> void:
	_score_at_level_start = score
	_total_at_level_start = total_crystals
	total_crystals += crystal_count


func restart_level() -> void:
	if SceneTransition.is_transitioning:
		return
	score = _score_at_level_start
	total_crystals = _total_at_level_start
	go_to(get_tree().current_scene.scene_file_path)


func go_to_main_menu() -> void:
	go_to(MAIN_MENU)


func go_to(scene_path: String) -> void:
	SceneTransition.load_scene(load(scene_path))


func get_time_text() -> String:
	var seconds := int(play_time)
	return "%d:%02d" % [seconds / 60, seconds % 60]
