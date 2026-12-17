extends CanvasLayer

@onready var controls = $Overlay/CenterContainer/VBoxContainer

func _ready() -> void:
	controls.get_node("RestartButton").pressed.connect(_continue)
	controls.get_node("MenuButton").pressed.connect(GameManager.return_to_menu)
	GameManager.state_changed.connect(_on_state_changed)

func _continue() -> void:
	if GameManager.state == GameManager.State.VICTORY:
		GameManager.play_level((GameManager.level + 1) % GameManager.HALLS.size())
	else:
		GameManager.restart_game()

func _on_state_changed(state: GameManager.State) -> void:
	$Overlay.visible = state in [GameManager.State.VICTORY, GameManager.State.DEFEAT]
	if not $Overlay.visible:
		return

	var title: Label = controls.get_node("Title")
	var action: Button = controls.get_node("RestartButton")
	if state == GameManager.State.DEFEAT:
		title.text = "Out of flasks"
		action.text = "Retry"
	elif GameManager.level == GameManager.HALLS.size() - 1:
		title.text = "Core destroyed"
		action.text = "Play Again"
	else:
		title.text = "Chamber cleared"
		action.text = "Next Level"
	action.grab_focus()
