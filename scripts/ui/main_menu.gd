extends Control

func _ready() -> void:
	var box = $CenterContainer/VBoxContainer
	box.get_node("PlayButton").pressed.connect(GameManager.play_level.bind(0))
	box.get_node("SettingsButton").pressed.connect($SettingsMenu.open)
	box.get_node("JournalButton").pressed.connect(Journal.open)
	box.get_node("ExitButton").pressed.connect(get_tree().quit)
	box.get_node("PlayButton").grab_focus()
