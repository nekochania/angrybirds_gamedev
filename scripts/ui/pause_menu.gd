extends CanvasLayer

@onready var overlay = $Overlay
@onready var buttons = $Overlay/CenterContainer/VBoxContainer


func _ready() -> void:
	buttons.get_node("ResumeButton").pressed.connect(GameManager.resume_game)
	buttons.get_node("RestartButton").pressed.connect(GameManager.restart_game)
	buttons.get_node("JournalButton").pressed.connect(Journal.open)
	buttons.get_node("MenuButton").pressed.connect(GameManager.return_to_menu)
	buttons.get_node("SettingsButton").pressed.connect($Overlay/SettingsMenu.open)

	GameManager.state_changed.connect(_on_state_changed)


func _unhandled_input(event: InputEvent) -> void:
	if Journal.visible:
		return
	if event.is_action_pressed(&"journal") and overlay.visible and not $Overlay/SettingsMenu/Overlay.visible:
		Journal.open()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		if GameManager.state == GameManager.State.PLAYING:
			GameManager.pause_game()
		elif GameManager.state == GameManager.State.PAUSED:
			GameManager.resume_game()

		get_viewport().set_input_as_handled()


func _on_state_changed(state: GameManager.State) -> void:
	overlay.visible = state == GameManager.State.PAUSED
