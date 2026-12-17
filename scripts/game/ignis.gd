extends "res://scripts/game/reaction.gd"

func radius_for(_block: Block) -> float:
	return 129.0

func affect(block: Block, center: Vector2, closest: Vector2, distance: float) -> void:
	var substance := block.profile.substance
	GameManager.discoveries.record(substance, Discoveries.Reagent.IGNIS)
	var strength := 1.0 - distance / radius_for(block)
	var impulse := ((block.global_position-center).normalized()+Vector2.UP*0.52)*strength*1050
	block.apply_impulse(impulse,block.to_global(closest) - block.global_position)
	if block.state == Block.State.FROZEN:
		GameManager.discoveries.combo(Id.THERMAL_SHOCK)
		block.detonate(118,62)
		return
	match substance:
		Block.Substance.WOOD:
			block.ignite()
		Block.Substance.METAL:
			block.ignite()
			block.damage(strength*109)
		Block.Substance.STONE:
			block.damage(maxf(28,strength*109))
		Block.Substance.GLASS:
			block.detonate(82,30)
		Block.Substance.BIOMASS:
			if block.state == Block.State.GROWING:
				GameManager.discoveries.combo(Id.COMBUSTION)
				block.detonate(232,155)
			else:
				block.detonate(145,84)
