extends Node

const Discoveries = preload("res://scripts/game/discoveries.gd")
const TEST_PATH := "user://reaction-test.cfg"
const Hall = preload("res://scenes/game/levels/hall3.tscn")
const Block = preload("res://scripts/game/block.gd")
const SAMPLES = ["Timber","Metal9","Stone3","Glass16","Culture"]
var failed := false
var reagents = [
	preload("res://resources/reagents/ignis.tres"),
	preload("res://resources/reagents/vitriol.tres"),
	preload("res://resources/reagents/glacies.tres")
]

func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failed = true

func sample(row: int) -> Block:
	var hall := Hall.instantiate()
	var block: Block = hall.get_node(SAMPLES[row])
	hall.remove_child(block)
	hall.free()
	block.freeze = true
	add_child(block)
	return block

func apply(block: Block, reagent: int) -> void:
	var blocks: Array[Block] = [block]
	reagents[reagent].apply(block.position-Vector2(block.extent.x/2+11,0),null,blocks)

func check_effects() -> void:
	var hall := Hall.instantiate()
	add_child(hall)
	var metal: Block = hall.get_node("Metal9")
	var other: Block = hall.get_node("Metal11")
	check(metal.profile == other.profile, "Shared immutable profile")
	check(metal.art.surface != other.art.surface, "Local damage shader")
	var original_corrosion: Variant = other.art.surface.get_shader_parameter("corrosion")
	metal.corrode()
	metal._physics_process(0.16)
	metal.corrode()
	check(is_equal_approx(metal.art.surface.get_shader_parameter("corrosion"), 0.5), "Corrosion progress")
	check(other.art.surface.get_shader_parameter("corrosion") == original_corrosion, "Independent corrosion")
	metal.chill()
	metal._physics_process(1.0)
	check(not metal.broken and not metal.has_pending_reaction(), "Ice stops corrosion")
	check(metal.art.surface.get_shader_parameter("frost") and not metal.art.surface.get_shader_parameter("corrosion"), "Clean frost")
	check(not other.art.surface.get_shader_parameter("frost") and other.hp == other.profile.durability, "Independent frost and HP")
	metal.corrode()
	metal._physics_process(0.2)
	metal.corrode()
	metal._physics_process(0.13)
	check(metal.broken, "New acid works without restarting active corrosion")
	check(other.art.surface.get_shader_parameter("corrosion") == original_corrosion, "No residual corrosion on neighbor")

	var stone: Block = hall.get_node("Stone3")
	stone.erode(44)
	stone._physics_process(1.0)
	check(is_equal_approx(stone.hp, stone.profile.durability - 44), "Finite erosion damage")
	check(not stone.art.surface.get_shader_parameter("corrosion"), "Erosion overlay cleared")
	stone.erode(44)
	stone.chill()
	stone._physics_process(1.0)
	check(stone.hp == 16 and not stone.broken, "Ice stops erosion")

	var bio: Block = hall.get_node("Culture")
	var wood: Block = hall.get_node("Timber")
	var size_before := bio.extent
	check(bio.collision.shape == wood.collision.shape, "Shared initial shape")
	bio.grow()
	bio._physics_process(0.21)
	bio.grow()
	check(bio.mass == 7.5 and bio.extent.x > size_before.x, "Growth does not stack")
	check(bio.collision.shape.size == bio.extent and is_equal_approx(bio.art.scale.x * size_before.x, bio.extent.x), "Growth matches collider")
	check(wood.collision.shape.size == size_before, "Independent rectangle")
	bio.chill()
	bio.grow()
	bio.chill()
	bio._physics_process(1.0)
	check(bio.mass == 10 and bio.extent == size_before and bio.art.scale == Vector2.ONE, "Crystallization interrupts growth")
	check(not bio.art.surface.get_shader_parameter("saturated") and not bio.has_pending_reaction(), "Growth reset")
	wood.ignite()
	wood._physics_process(0.5)
	wood.ignite()
	wood._physics_process(0.36)
	check(wood.broken, "Heat does not restart burn")
	other.position.x = -91
	stone.position.y = 821
	hall._physics_process(0.01)
	check(other.broken and stone.broken, "Multiple blocks out of bounds")
	hall.free()

func _ready() -> void:
	GameManager.discoveries = Discoveries.new()
	check_effects()
	var wood := sample(0)
	apply(wood, 0)
	apply(wood, 2)
	check(not GameManager.discoveries.has(Discoveries.Id.THERMAL_SHOCK), "Cooling hot wood is not thermal shock")
	wood.free()
	var legacy := ConfigFile.new()
	legacy.set_value("log", "entries", [0, 4, 11, 15, 18])
	check(legacy.save(TEST_PATH) == OK, "Legacy fixture")
	GameManager.discoveries = Discoveries.new(TEST_PATH)
	Journal.open()
	check(Journal.get_node("Page/Progress").text == "03 / 15 reactions", "Legacy progress excludes combos")
	check(Journal.get_node("%WoodIgnis").text == "Spreads fire", "Legacy wood")
	check(Journal.get_node("%MetalVitriol").text == "Dissolves", "Legacy metal")
	check(Journal.get_node("%GlassGlacies").text == "Splinters", "Legacy glass")
	check(Journal.get_node("%ThermalShock").text == "Thermal Shock", "Legacy combo")
	check(Journal.get_node("%Crystallization").text == "Crystallization", "Legacy last combo")
	check(Journal.get_node("%StoneIgnis").text == "?", "Unknown entry hidden")
	Journal.close()
	var notifications: Array[String] = []
	GameManager.discoveries.discovered.connect(func(message: String): notifications.append(message))
	for row in 5:
		for reagent in 3:
			var b := sample(row)
			apply(b,reagent)
			var id := 3*row+reagent
			check(GameManager.discoveries.has(id),"Entry %d"%id)
			match id:
				0,3: check(b.state == Block.State.HOT,"Heat")
				1,4,7: check(b.has_pending_reaction(),"Decay")
				2,5,8,14: check(b.state == Block.State.FROZEN,"Ice")
				6,10: check(b.hp < b.profile.durability and not b.broken,"Damage")
				9,11,12: check(b.broken,"Destruction")
				13: check(b.state == Block.State.GROWING and b.mass>3,"Growth")
			b.free()
	var pairs := [[2,2,0],[1,0,2],[4,1,0],[4,1,2]]
	for i in 4:
		var combo: Array = pairs[i]
		var b := sample(combo[0])
		apply(b,combo[1])
		apply(b,combo[2])
		check(b.broken if i<3 else (b.mass==10 and b.state == Block.State.FROZEN),"Combo %d"%i)
		b.free()
	check(notifications.size() == 14, "Only new discoveries notify")
	GameManager.discoveries = Discoveries.new(TEST_PATH)
	for id in 19:
		check(GameManager.discoveries.has(id), "Saved discovery %d" % id)
	Journal.open()
	check(Journal.get_node("Page/Progress").text=="15 / 15 reactions","Journal progress")
	Journal.close()
	print("FAILED" if failed else "PASS effect transitions, isolation, bounds, 15 interactions, 4 combos, journal persistence")
	get_tree().quit(1 if failed else 0)
