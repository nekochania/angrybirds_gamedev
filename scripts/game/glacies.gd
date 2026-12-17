extends "res://scripts/game/reaction.gd"

func radius_for(block: Block) -> float:
	return block.profile.freeze_radius

func affect(block: Block, _center: Vector2, _closest: Vector2, _distance: float) -> void:
	var substance := block.profile.substance
	GameManager.discoveries.record(substance, Discoveries.Reagent.GLACIES)
	if block.state == Block.State.HOT:
		if block.is_metal():
			GameManager.discoveries.combo(Id.RAPID_COOLING)
		block.detonate(105, 60)
	elif substance == Block.Substance.GLASS:
		block.damage(block.hp)
	else:
		if block.state == Block.State.GROWING:
			GameManager.discoveries.combo(Id.CRYSTALLIZATION)
		block.chill()
