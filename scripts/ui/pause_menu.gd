extends CanvasLayer

@onready var overlay = $Overlay
@onready var buttons = $Overlay/CenterContainer/VBoxContainer


func _ready() -> void:
	overlay.hide()

	buttons.get_node("ResumeButton").pressed.connect(GameManager.resume_game)
	buttons.get_node("RestartButton").pressed.connect(GameManager.restart_game)
	buttons.get_node("MenuButton").pressed.connect(GameManager.return_to_menu)
	buttons.get_node("SettingsButton").pressed.connect(_open_settings)

	GameManager.state_changed.connect(_on_state_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if GameManager.state == GameManager.State.PLAYING:
			GameManager.pause_game()
		elif GameManager.state == GameManager.State.PAUSED:
			GameManager.resume_game()

		get_viewport().set_input_as_handled()


func _on_state_changed(state: GameManager.State) -> void:
	overlay.visible = state == GameManager.State.PAUSED


func _open_settings() -> void:
	$SettingsMenu.open()
