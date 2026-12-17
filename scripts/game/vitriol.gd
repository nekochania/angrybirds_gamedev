extends "res://scripts/game/reaction.gd"

func radius_for(_block: Block) -> float:
	return 78.0

func takes_impact(block: Block, distance: float) -> bool:
	# Acid weakens nearby glass. A direct hit also strikes it with the flask.
	return block.profile.substance == Block.Substance.GLASS or super.takes_impact(block, distance)

func affect(block: Block, _center: Vector2, _closest: Vector2, _distance: float) -> void:
	var substance := block.profile.substance
	if substance == Block.Substance.BIOMASS and block.state == Block.State.FROZEN:
		return
	GameManager.discoveries.record(substance, Discoveries.Reagent.VITRIOL)
	match substance:
		Block.Substance.METAL: block.corrode()
		Block.Substance.STONE: block.erode(44)
		Block.Substance.WOOD: block.erode(block.hp+1)
		Block.Substance.GLASS:
			block.damage(block.hp*0.76)
		Block.Substance.BIOMASS: block.grow()
