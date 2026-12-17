extends Node2D

signal cleared
signal blast_started(center: Vector2)
signal core_pulsed(center: Vector2)

const Block = preload("res://scripts/game/block.gd")

@export var title: String
@export var inventory: Array[int]
@export var light: Color
@export var latch: NodePath
@export var latched_bodies: Array[NodePath]

var blocks: Array[Block] = []
var targets := 0
var _elapsed := 0.0
var _quiet := 0.0

func advance_settling(dt: float) -> bool:
	_elapsed += dt
	_quiet += dt
	for block in blocks:
		if block.has_pending_reaction() or block.linear_velocity.length() > 12 or absf(block.angular_velocity) > 0.25:
			_quiet = 0.0
			break
	if _elapsed < 5.0 and (_elapsed < 0.65 or _quiet < 0.35):
		return false
	_elapsed = 0.0
	_quiet = 0.0
	return true

func _ready() -> void:
	if not latch.is_empty():
		get_node(latch).shattered.connect(_release_platform)

	for block in get_children():
		if block is Block:
			blocks.append(block)
			block.shattered.connect(_shatter)
			block.heat_wave.connect(_conduct)
			block.blast.connect(_secondary_blast, CONNECT_DEFERRED)
			if block.is_target():
				targets += 1

func _physics_process(_dt: float) -> void:
	# Shattering removes the current block synchronously.
	for i in range(blocks.size() - 1, -1, -1):
		var block := blocks[i]
		var p := block.position
		if p.y > 820 or p.x < -90 or p.x > 1370:
			block.damage(block.hp)

func _release_platform(_support: Node) -> void:
	for path in latched_bodies:
		var body := get_node_or_null(path)
		if body:
			body.set_deferred("freeze",false)

func _conduct(source: Block) -> void:
	for other in blocks:
		if other == source or other.state == Block.State.HOT:
			continue
		if other.profile.substance != Block.Substance.WOOD and not other.is_metal():
			continue
		var nearest := source.to_global(source.closest_local_point(other.global_position))
		var gap: float = other.distance_to_surface(nearest)
		if gap < (56 if source.profile.substance == Block.Substance.WOOD else 12):
			other.ignite.call_deferred()

func _shatter(block: Block) -> void:
	blocks.erase(block)
	for other in blocks:
		other.set_deferred("sleeping",false)
	if block.profile.is_core:
		_core_pulse.call_deferred(block.global_position)
	if block.is_target():
		targets -= 1
		if targets == 0:
			cleared.emit()

func _secondary_blast(center: Vector2, radius: float, power: float) -> void:
	blast_started.emit(center)
	_apply_blast(center, radius, power, power * 4.0)

func _core_pulse(center: Vector2) -> void:
	core_pulsed.emit(center)
	_apply_blast(center, 365.0, 180.0, 1650.0)

func _apply_blast(center: Vector2, radius: float, damage: float, impulse: float) -> void:
	# Shattering a block removes it from the live list immediately.
	for block: Block in blocks.duplicate():
		var offset := block.global_position - center
		var strength := 1.0 - offset.length() / radius
		if strength <= 0.0:
			continue
		block.apply_central_impulse(offset.normalized() * impulse * strength)
		block.damage(damage * strength)
