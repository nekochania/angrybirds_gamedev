extends Node

enum State {
	MENU,
	PLAYING,
	PAUSED,
	VICTORY,
	DEFEAT
}

signal state_changed(new_state: State)

const Discoveries = preload("res://scripts/game/discoveries.gd")
const SETTINGS_PATH := "user://settings.cfg"
const HALLS := [
	"res://scenes/game/levels/hall1.tscn",
	"res://scenes/game/levels/hall2.tscn",
	"res://scenes/game/levels/hall3.tscn"
]

var discoveries := Discoveries.new("user://experiments.cfg")
var show_trajectory := true
var reduced_effects := false
var _settings := ConfigFile.new()
var level := 0
var state: State = State.MENU


func _ready() -> void:
	if _settings.load(SETTINGS_PATH) == OK:
		show_trajectory = _settings.get_value("game", "trajectory", true)
		reduced_effects = _settings.get_value("game", "reduced_effects", false)

func save_preferences(guide: bool, reduced: bool) -> void:
	if guide == show_trajectory and reduced == reduced_effects:
		return
	show_trajectory = guide
	reduced_effects = reduced
	_settings.set_value("game", "trajectory", guide)
	_settings.set_value("game", "reduced_effects", reduced)
	if _settings.save(SETTINGS_PATH) != OK:
		push_warning("Could not save settings")

func set_state(new_state: State) -> void:
	if state == new_state:
		return
	state = new_state
	get_tree().paused = state in [
		State.PAUSED,
		State.VICTORY,
		State.DEFEAT
	]
	state_changed.emit(state)


func pause_game() -> void:
	set_state(State.PAUSED)


func resume_game() -> void:
	set_state(State.PLAYING)


func restart_game() -> void:
	set_state(State.PLAYING)
	get_tree().reload_current_scene()


func return_to_menu() -> void:
	set_state(State.MENU)
	get_tree().change_scene_to_file(
		"res://scenes/ui/main_menu.tscn"
	)


func finish_game(won: bool) -> void:
	set_state(State.VICTORY if won else State.DEFEAT)


func play_level(index: int) -> void:
	level = index
	set_state(State.PLAYING)
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")
