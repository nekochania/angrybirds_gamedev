extends RefCounted

signal discovered(description: String)

const MaterialProfile = preload("res://scripts/game/block_material.gd")
const Substance = MaterialProfile.Substance

# Permanent IDs in experiments.cfg. Never reuse or renumber them.
enum Id {
	WOOD_IGNIS = 0,
	WOOD_VITRIOL = 1,
	WOOD_GLACIES = 2,
	METAL_IGNIS = 3,
	METAL_VITRIOL = 4,
	METAL_GLACIES = 5,
	STONE_IGNIS = 6,
	STONE_VITRIOL = 7,
	STONE_GLACIES = 8,
	GLASS_IGNIS = 9,
	GLASS_VITRIOL = 10,
	GLASS_GLACIES = 11,
	BIOMASS_IGNIS = 12,
	BIOMASS_VITRIOL = 13,
	BIOMASS_GLACIES = 14,
	THERMAL_SHOCK = 15,
	RAPID_COOLING = 16,
	COMBUSTION = 17,
	CRYSTALLIZATION = 18,
}

enum Reagent { IGNIS, VITRIOL, GLACIES }

const REACTIONS = {
	Substance.WOOD: {
		Reagent.IGNIS: Id.WOOD_IGNIS,
		Reagent.VITRIOL: Id.WOOD_VITRIOL,
		Reagent.GLACIES: Id.WOOD_GLACIES,
	},
	Substance.METAL: {
		Reagent.IGNIS: Id.METAL_IGNIS,
		Reagent.VITRIOL: Id.METAL_VITRIOL,
		Reagent.GLACIES: Id.METAL_GLACIES,
	},
	Substance.STONE: {
		Reagent.IGNIS: Id.STONE_IGNIS,
		Reagent.VITRIOL: Id.STONE_VITRIOL,
		Reagent.GLACIES: Id.STONE_GLACIES,
	},
	Substance.GLASS: {
		Reagent.IGNIS: Id.GLASS_IGNIS,
		Reagent.VITRIOL: Id.GLASS_VITRIOL,
		Reagent.GLACIES: Id.GLASS_GLACIES,
	},
	Substance.BIOMASS: {
		Reagent.IGNIS: Id.BIOMASS_IGNIS,
		Reagent.VITRIOL: Id.BIOMASS_VITRIOL,
		Reagent.GLACIES: Id.BIOMASS_GLACIES,
	},
}

const RESULTS = {
	Id.WOOD_IGNIS: "Spreads fire",
	Id.WOOD_VITRIOL: "Rots away",
	Id.WOOD_GLACIES: "Turns brittle",
	Id.METAL_IGNIS: "Conducts heat",
	Id.METAL_VITRIOL: "Dissolves",
	Id.METAL_GLACIES: "Turns brittle",
	Id.STONE_IGNIS: "Cracks",
	Id.STONE_VITRIOL: "Erodes",
	Id.STONE_GLACIES: "Turns brittle",
	Id.GLASS_IGNIS: "Bursts",
	Id.GLASS_VITRIOL: "Weakens",
	Id.GLASS_GLACIES: "Splinters",
	Id.BIOMASS_IGNIS: "Detonates",
	Id.BIOMASS_VITRIOL: "Gains mass",
	Id.BIOMASS_GLACIES: "Freezes",
}
const COMBOS = {
	Id.THERMAL_SHOCK: "Thermal Shock",
	Id.RAPID_COOLING: "Rapid Cooling",
	Id.COMBUSTION: "Combustion",
	Id.CRYSTALLIZATION: "Crystallization",
}

var _path: String
var _entries: Array = []

func _init(path := "") -> void:
	_path = path
	if path.is_empty():
		return
	var file := ConfigFile.new()
	if file.load(path) == OK:
		var saved: Variant = file.get_value("log", "entries", [])
		if saved is Array:
			_entries = saved

func has(id: Id) -> bool:
	return id in _entries

func record(material: MaterialProfile.Substance, reagent: Reagent) -> void:
	var id: Id = REACTIONS[material][reagent]
	_unlock(id, Substance.find_key(material).capitalize() + "  /  " + RESULTS[id])

func combo(id: Id) -> void:
	_unlock(id, COMBOS[id])

func _unlock(id: Id, description: String) -> void:
	if has(id):
		return
	_entries.append(id)
	if not _path.is_empty():
		var file := ConfigFile.new()
		file.set_value("log", "entries", _entries)
		if file.save(_path) != OK:
			push_warning("Could not save experiment log")
	discovered.emit(description)
