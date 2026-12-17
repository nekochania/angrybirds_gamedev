class_name LabBlock
extends RigidBody2D

signal shattered(block)
signal chipped(block)
signal bloomed(block)
signal heat_wave(block)
signal blast(origin: Vector2, radius: float, power: float)

const BlockArt = preload("res://scripts/game/block_art.gd")
const MaterialProfile = preload("res://scripts/game/block_material.gd")
const Substance = MaterialProfile.Substance
const CORROSION_TIME := 0.32
const EROSION_TIME := 0.9
const GROWTH_TIME := 0.42

enum State { NORMAL, HOT, FROZEN, GROWING }

@export var profile: MaterialProfile
@onready var art: BlockArt = $Art
@onready var collision: CollisionShape2D = $Collision

var state := State.NORMAL
var extent: Vector2
var hp: float
var broken := false
var previous_speed := Vector2.ZERO
var _stage := 0
var _impact_delay := 0.0
var _burn := 0.0
var _erosion := 0.0
var _erosion_rate := 0.0
var _corrosion := 0.0
var _base_width: float
var _growth := 0.0

func _ready() -> void:
	extent = collision.shape.size
	_base_width = extent.x
	hp = profile.durability
	mass = profile.mass

func _physics_process(dt: float) -> void:
	previous_speed = linear_velocity
	_impact_delay = maxf(0.0, _impact_delay - dt)
	if _growth > 0.0:
		_growth = maxf(0.0, _growth - dt)
		_resize(lerpf(1.35, 1.0, _growth / GROWTH_TIME))
	if _burn > 0.0:
		_burn = maxf(0.0, _burn - dt)
		if _burn == 0.0:
			damage(hp)
			return
	if _erosion > 0.0:
		var tick := minf(_erosion, dt)
		_erosion -= tick
		damage(_erosion_rate * tick)
		if _erosion == 0.0:
			_erosion_rate = 0.0
			art.set_corrosion(0.0)
	elif _corrosion > 0.0:
		_corrosion = maxf(0.0, _corrosion - dt)
		art.set_corrosion(1.0 - _corrosion / CORROSION_TIME)
		if _corrosion == 0.0:
			damage(hp)

func closest_local_point(world_point: Vector2) -> Vector2:
	return to_local(world_point).clamp(-extent / 2, extent / 2)

func distance_to_surface(world_point: Vector2) -> float:
	return to_local(world_point).distance_to(closest_local_point(world_point))

func _contact(body: Node) -> void:
	if broken or _impact_delay > 0.0:
		return
	var relative := previous_speed
	if body is LabBlock:
		relative -= body.previous_speed
	elif body is RigidBody2D:
		relative -= body.linear_velocity
	# Sliding along the floor is not another fall.
	var speed := absf(relative.y) if body is StaticBody2D else relative.length()
	if speed > 115:
		_impact_delay = 0.075
		damage(speed * (0.26 if is_target() else 0.095))

func damage(amount: float) -> void:
	if broken or amount <= 0.0:
		return
	hp -= amount
	if hp <= 0:
		broken = true
		shattered.emit(self)
		queue_free()
		return
	var fraction := hp / profile.durability
	var stage := 2 if fraction < 0.4 else (1 if fraction < 0.82 else 0)
	if stage > _stage:
		_stage = stage
		art.set_stage(stage)
		chipped.emit(self)

func is_corroding() -> bool:
	return _corrosion > 0.0

func corrode() -> void:
	if broken or is_corroding():
		return
	_corrosion = CORROSION_TIME
	chipped.emit(self)

func has_pending_reaction() -> bool:
	return _burn > 0.0 or _corrosion > 0.0 or _erosion > 0.0 or _growth > 0.0

func ignite() -> void:
	if broken or state != State.NORMAL:
		return
	state = State.HOT
	art.heat()
	if profile.substance == Substance.WOOD:
		_burn = 0.85
	heat_wave.emit(self)

func erode(amount: float) -> void:
	if broken or amount <= 0.0:
		return
	_erosion = EROSION_TIME
	_erosion_rate = amount / EROSION_TIME
	art.set_corrosion(0.31)

func grow() -> void:
	if broken or state != State.NORMAL or profile.substance != Substance.BIOMASS:
		return
	state = State.GROWING
	mass = profile.mass * 2.5
	# Other supports may share the original rectangle.
	collision.shape = collision.shape.duplicate()
	_growth = GROWTH_TIME
	art.bloom()
	bloomed.emit(self)

func _resize(factor: float) -> void:
	extent.x = _base_width * factor
	collision.shape.size = extent
	art.set_width_factor(factor)

func detonate(radius: float, power: float) -> void:
	if broken:
		return
	blast.emit(global_position, radius, power)
	damage(hp)

func chill() -> void:
	if broken or state == State.FROZEN:
		return
	if state == State.GROWING:
		_growth = 0.0
		_resize(1.0)
		mass = 10.0
	state = State.FROZEN
	_burn = 0.0
	_erosion = 0.0
	_erosion_rate = 0.0
	_corrosion = 0.0
	art.frost()
	damage(hp - 16.0)

func is_target() -> bool:
	return profile.substance == Substance.GLASS

func is_metal() -> bool:
	return profile.substance == Substance.METAL
