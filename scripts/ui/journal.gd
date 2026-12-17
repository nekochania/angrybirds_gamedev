extends CanvasLayer

const Discoveries = preload("res://scripts/game/discoveries.gd")
const Id = Discoveries.Id

@onready var cells: Dictionary[Id, Label] = {
	Id.WOOD_IGNIS: %WoodIgnis,
	Id.WOOD_VITRIOL: %WoodVitriol,
	Id.WOOD_GLACIES: %WoodGlacies,
	Id.METAL_IGNIS: %MetalIgnis,
	Id.METAL_VITRIOL: %MetalVitriol,
	Id.METAL_GLACIES: %MetalGlacies,
	Id.STONE_IGNIS: %StoneIgnis,
	Id.STONE_VITRIOL: %StoneVitriol,
	Id.STONE_GLACIES: %StoneGlacies,
	Id.GLASS_IGNIS: %GlassIgnis,
	Id.GLASS_VITRIOL: %GlassVitriol,
	Id.GLASS_GLACIES: %GlassGlacies,
	Id.BIOMASS_IGNIS: %BiomassIgnis,
	Id.BIOMASS_VITRIOL: %BiomassVitriol,
	Id.BIOMASS_GLACIES: %BiomassGlacies,
	Id.THERMAL_SHOCK: %ThermalShock,
	Id.RAPID_COOLING: %RapidCooling,
	Id.COMBUSTION: %Combustion,
	Id.CRYSTALLIZATION: %Crystallization,
}

var previous_pause := false
var previous_focus: Control

func _input(event: InputEvent) -> void:
	var shortcut := event.is_action_pressed(&"journal")
	if visible and (shortcut or event.is_action_pressed("pause")):
		close()
	elif shortcut and GameManager.state==GameManager.State.PLAYING:
		open()
	else:
		return
	get_viewport().set_input_as_handled()

func open() -> void:
	if visible:
		return
	previous_focus = get_viewport().gui_get_focus_owner()
	previous_pause = get_tree().paused
	get_tree().paused = true
	var count := 0
	for id in cells:
		var unlocked := GameManager.discoveries.has(id)
		if id in Discoveries.RESULTS:
			cells[id].text = Discoveries.RESULTS[id] if unlocked else "?"
			if unlocked:
				count += 1
		else:
			cells[id].text = Discoveries.COMBOS[id] if unlocked else "?"
	$Page/Progress.text = "%02d / %d reactions" % [count, Discoveries.RESULTS.size()]
	$Page/Book.stop()
	$Page/Book.play(&"open")
	show()
	$Page/Close.grab_focus()

func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = previous_pause
	if is_instance_valid(previous_focus):
		previous_focus.grab_focus()
