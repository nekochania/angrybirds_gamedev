extends CanvasLayer

@onready var overlay = $Overlay
@onready var controls = $Overlay/CenterContainer/VBoxContainer


func _ready() -> void:
	overlay.hide()

	controls.get_node("RestartButton").pressed.connect(GameManager.restart_game)
	controls.get_node("MenuButton").pressed.connect(GameManager.return_to_menu)

	GameManager.state_changed.connect(_on_state_changed)


func _on_state_changed(state: GameManager.State) -> void:
	if state == GameManager.State.VICTORY:
		controls.get_node("Title").text = "Victory"
		overlay.show()

	elif state == GameManager.State.DEFEAT:
		controls.get_node("Title").text = "Defeat"
		overlay.show()

	else:
		overlay.hide()
