@abstract
extends Resource

@export var texture: Texture2D
@export var tint: Color
@export var impact: StringName
@export var shortcut: StringName

const Discoveries = preload("res://scripts/game/discoveries.gd")
const Id = Discoveries.Id
const Block = preload("res://scripts/game/block.gd")

const IMPACT_DAMAGE := 26.0

func apply(center: Vector2, hit: Object, blocks: Array[Block]) -> void:
	# A reaction can remove several blocks from the original list.
	for block: Block in blocks.duplicate():
		if block.broken:
			continue
		var closest := block.closest_local_point(center)
		var distance := block.to_local(center).distance_to(closest)
		if distance < radius_for(block):
			affect(block, center, closest, distance)
		if block == hit and not block.broken and takes_impact(block, distance):
			block.damage(IMPACT_DAMAGE)

func takes_impact(block: Block, distance: float) -> bool:
	return distance >= radius_for(block)

@abstract func radius_for(block: Block) -> float

@abstract func affect(block: Block, center: Vector2, closest: Vector2, distance: float) -> void
