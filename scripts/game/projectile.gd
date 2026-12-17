extends CharacterBody2D

signal moved(point: Vector2)
signal landed(point: Vector2, body: Object)

const Reaction = preload("res://scripts/game/reaction.gd")

@export var gravity := Vector2(0, 980)
@export var lifetime := 4.0
@export var limits := Vector2(1310, 730)
@export var trail_length := 14
var age := 0.0

func _ready() -> void:
	set_physics_process(false)

func launch(speed: Vector2, reagent: Reaction) -> void:
	velocity = speed
	$Flask.texture = reagent.texture
	$Trail.modulate = reagent.tint
	collision_layer = 1
	show()
	set_physics_process(true)

func _motion(speed: Vector2, dt: float) -> Vector2:
	return speed * dt + gravity * dt * dt * 0.5

func _expired(point: Vector2, time: float) -> bool:
	return point.x > limits.x or point.y > limits.y or time > lifetime

func predict(line: Line2D, speed: Vector2, dt: float) -> void:
	# Sweep the actual flask shape against the current physics snapshot.
	var pose := global_transform
	var hit := KinematicCollision2D.new()
	var time := 0.0
	line.clear_points()
	line.add_point(line.to_local(pose.origin))
	while not _expired(pose.origin, time):
		time += dt
		var motion := _motion(speed, dt)
		if test_move(pose, motion, hit, safe_margin):
			line.add_point(line.to_local(pose.origin + hit.get_travel()))
			break
		pose.origin += motion
		speed += gravity * dt
		line.add_point(line.to_local(pose.origin))

func _physics_process(dt: float) -> void:
	age += dt
	var trail: Line2D = $Trail
	trail.add_point(trail.to_local(global_position))
	if trail.get_point_count() > trail_length:
		trail.remove_point(0)
	var motion := _motion(velocity, dt)
	velocity += gravity * dt
	rotation += 7 * dt
	var hit := move_and_collide(motion)
	moved.emit(global_position)
	if hit or _expired(global_position, age):
		landed.emit(global_position, hit.get_collider() if hit else null)
		queue_free()
