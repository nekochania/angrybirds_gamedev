extends Node

enum State {
	MENU,
	PLAYING,
	PAUSED,
	VICTORY,
	DEFEAT
}

signal state_changed(new_state: State)

var state: State = State.MENU


func set_state(new_state: State) -> void:
	state = new_state
	get_tree().paused = state in [
		State.PAUSED,
		State.VICTORY,
		State.DEFEAT
	]
	state_changed.emit(state)


func start_game(scene_path: String) -> void:
	set_state(State.PLAYING)
	get_tree().change_scene_to_file(scene_path)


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
