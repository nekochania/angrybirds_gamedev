extends Node2D

@onready var buttons = $CanvasLayer/TestUI/CenterContainer/VBoxContainer


func _ready() -> void:
	buttons.get_node("WinButton").pressed.connect(_on_win)
	buttons.get_node("LoseButton").pressed.connect(_on_lose)
	buttons.get_node("MenuButton").pressed.connect(_on_menu)

func _on_settings_pressed() -> void:
	$SettingsMenu.open()

func _on_win() -> void:
	GameManager.finish_game(true)


func _on_lose() -> void:
	GameManager.finish_game(false)


func _on_menu() -> void:
	GameManager.return_to_menu()
