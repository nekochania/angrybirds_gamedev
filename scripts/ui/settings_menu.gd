extends CanvasLayer

@onready var overlay: Control = $Overlay
@onready var controls: VBoxContainer = $Overlay/CenterContainer/VBoxContainer
@onready var guide: CheckBox = controls.get_node("AimGuide")
@onready var reduced: CheckBox = controls.get_node("ReducedEffects")

var previous_focus: Control

func _ready() -> void:
	controls.get_node("BackButton").pressed.connect(close)

func open() -> void:
	previous_focus = get_viewport().gui_get_focus_owner()
	guide.button_pressed = GameManager.show_trajectory
	reduced.button_pressed = GameManager.reduced_effects
	overlay.show()
	guide.grab_focus()

func close() -> void:
	GameManager.save_preferences(guide.button_pressed, reduced.button_pressed)
	overlay.hide()
	if is_instance_valid(previous_focus):
		previous_focus.grab_focus()

func _input(event: InputEvent) -> void:
	if overlay.visible and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
