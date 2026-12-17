extends Node2D

const Hall = preload("res://scripts/game/hall.gd")
const Block = preload("res://scripts/game/block.gd")
const Fragment = preload("res://scenes/game/fragment.tscn")
const Burst = preload("res://scenes/game/burst.tscn")
const ReactionFX = preload("res://scenes/game/reaction_fx.tscn")
const Reaction = preload("res://scripts/game/reaction.gd")
const LIMIT := 48

func watch(hall: Hall) -> void:
	hall.blast_started.connect(flash.bind(&"blast", 3.0))
	hall.core_pulsed.connect(core_pulse)
	for block in hall.blocks:
		block.shattered.connect(fracture)
		block.bloomed.connect(bloom)
		block.chipped.connect(chip)

func flash(at: Vector2, animation: StringName, magnification := 2.0) -> void:
	var fx := ReactionFX.instantiate() as AnimatedSprite2D
	fx.position = to_local(at)
	fx.scale = Vector2.ONE * magnification
	add_child(fx)
	fx.play(animation)

func core_pulse(center: Vector2) -> void:
	flash(center, &"core", 5.0)
	burst(center, Color("d593ff"), 24)

func bloom(block: Block) -> void:
	flash(block.global_position, &"grow")

func impact(at: Vector2, reagent: Reaction) -> void:
	flash(at, reagent.impact, 3.0)
	burst(at, reagent.tint, 12)

func burst(p: Vector2, color: Color, count: int) -> void:
	var particles := Burst.instantiate()
	particles.position = to_local(p)
	particles.modulate = color
	particles.amount = maxi(1, count / 3) if GameManager.reduced_effects else count
	add_child(particles)
	particles.emitting = true

func _debris_color(block: Block) -> Color:
	if block.state == Block.State.FROZEN:
		return Color("91e6fc")
	if block.is_corroding():
		return Color("b5f25a")
	return block.profile.debris_color

func chip(block: Block) -> void:
	burst(block.global_position,_debris_color(block),5)
	if block.is_corroding():
		flash(block.global_position, &"melt", 1.5)

func fracture(block: Block) -> void:
	# The body can be removed before the physics server accepts new colliders.
	var style := "Rock"
	if block.state == Block.State.FROZEN or block.is_target():
		style = "Shard"
	elif block.profile.substance == Block.Substance.WOOD:
		style = "Splinter"
	elif block.is_metal():
		style = "Scrap"
	if not block.profile.is_core:
		var animation := &"dust"
		if style == "Shard":
			animation = &"glacies"
		elif block.profile.substance == Block.Substance.STONE:
			animation = &"stone"
		flash(block.global_position, animation)
	var speed := block.linear_velocity.limit_length(420)
	_scatter.call_deferred(block.global_transform,block.extent,speed,style,_debris_color(block))

func _scatter(pose: Transform2D, size: Vector2, speed: Vector2, style: String, tint: Color) -> void:
	var count := clampi(ceili(size.length()/25),5,12)
	burst(pose.origin,tint,9)
	if GameManager.reduced_effects:
		count = 2
	for i in mini(count, LIMIT - get_child_count()):
		var piece := Fragment.instantiate() as RigidBody2D
		piece.get_node(style).show()
		piece.modulate = tint * Color(1.65,1.65,1.65,1)
		var offset := Vector2(randf_range(-0.45,0.45),randf_range(-0.45,0.45))*size
		piece.position = to_local(pose * offset)
		piece.rotation = pose.get_rotation() - global_rotation
		piece.linear_velocity = speed*0.52 + Vector2(randf_range(-152,152),randf_range(-245,-42))
		piece.angular_velocity = randf_range(-9,9)
		add_child(piece)
