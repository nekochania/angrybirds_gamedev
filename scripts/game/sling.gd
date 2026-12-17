extends Marker2D

signal released
signal launched(shot: Projectile)

const Projectile = preload("res://scripts/game/projectile.gd")
const Flask = preload("res://scenes/game/projectile.tscn")
const Reaction = preload("res://scripts/game/reaction.gd")

@export var power := 7.6
@export var max_pull := 151.0
@export var max_drop := 130.0
@export var grab_radius := 48.0
@export var min_speed := 105.0
@export var stretch := 63.0

@onready var girl: AnimatedSprite2D = $Girl
@onready var bottle: Sprite2D = $Bottle
@onready var elastic: Line2D = $Elastic
@onready var guide: Line2D = $Aim
var aiming := false
var speed := Vector2.ZERO
var _shot: Projectile
var _reagent: Reaction

func _ready() -> void:
	set_physics_process(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_cancel()

func prepare(reagent: Reaction) -> void:
	_reagent = reagent
	bottle.texture = reagent.texture
	$Bottle/Halo.modulate = reagent.tint
	bottle.show()
	_reset()

func _reset() -> void:
	aiming = false
	set_physics_process(false)
	guide.hide()
	$Bottle/Halo.show()
	_move_bottle(Vector2.ZERO)

func _cancel() -> void:
	if not aiming:
		return
	_shot.queue_free()
	girl.play(&"idle")
	_reset()

func handle_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var point: Vector2 = get_canvas_transform().affine_inverse() * event.position
	if event.is_canceled():
		_cancel()
	elif event.is_action_pressed(&"attack") and not aiming:
		if point.distance_to(bottle.global_position) >= grab_radius:
			return
		aiming = true
		_shot = Flask.instantiate()
		add_child(_shot)
		_shot.global_position = global_position
		$Bottle/Halo.hide()
		set_physics_process(true)
		_drag(point)
	elif aiming and event.is_action_released(&"attack"):
		_drag(point)
		if speed.length() < min_speed:
			_cancel()
		else:
			_throw()
	elif aiming and event is InputEventMouseMotion:
		_drag(point)

func _drag(point: Vector2) -> void:
	var pull := global_position - point
	pull.x = maxf(0, pull.x)
	pull.y = clampf(pull.y, -max_drop, 0)
	speed = pull.limit_length(max_pull) * power
	girl.animation = &"aim"
	girl.pause()
	girl.frame = 4 - roundi(4 * speed.length() / (max_pull * power))
	_move_bottle(to_local(global_position - speed * (stretch / (power * max_pull))))

func _move_bottle(point: Vector2) -> void:
	bottle.position = point
	elastic.set_point_position(1, point)

func _physics_process(dt: float) -> void:
	guide.visible = GameManager.show_trajectory
	if guide.visible:
		_shot.predict(guide, speed, dt)

func _throw() -> void:
	aiming = false
	set_physics_process(false)
	guide.hide()
	released.emit()
	girl.frame = mini(2, girl.frame)
	var snap := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	snap.tween_method(_move_bottle, bottle.position, Vector2.ZERO, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await snap.finished
	girl.frame = 2
	bottle.hide()
	girl.play(&"aim")
	_shot.launch(speed, _reagent)
	_shot.landed.connect(_on_landed)
	launched.emit(_shot)
	await get_tree().create_timer(0.23, false, true).timeout
	if girl.animation == &"aim" and not aiming:
		girl.play(&"idle")

func _on_landed(_point: Vector2, _body: Object) -> void:
	girl.play(&"idle")

func finish(won: bool) -> void:
	_cancel()
	bottle.hide()
	girl.play(&"win" if won else &"lose")
