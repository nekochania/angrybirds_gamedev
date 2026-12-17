extends Control

const Sling = preload("res://scripts/game/sling.gd")
const Hall = preload("res://scripts/game/hall.gd")
const Reaction = preload("res://scripts/game/reaction.gd")
const Projectile = preload("res://scripts/game/projectile.gd")
enum Phase { READY, THROW, FLIGHT, SETTLING, RESULT }

@export var reagents: Array[Reaction]
@onready var camera := $FollowCamera
@onready var sling: Sling = $World/Sling
@onready var hud := $HUD

var hall: Hall
var stock: Array[int]
var selected := 0
var phase := Phase.READY
var level := GameManager.level

func _ready() -> void:
	GameManager.set_state(GameManager.State.PLAYING)
	var scene: PackedScene = load(GameManager.HALLS[level])
	hall = scene.instantiate()
	$World.add_child(hall)
	$Effects.watch(hall)
	stock = hall.inventory.duplicate()
	hud.configure(hall.title, reagents)
	$Lab/Walls.material.set_shader_parameter("light",hall.light)
	camera.shifted.connect($Lab.parallax)
	hud.chosen.connect(_select)
	sling.released.connect(_on_released)
	sling.launched.connect(_on_launched)
	_select(0)

func _select(i: int) -> void:
	if phase == Phase.READY and not sling.aiming and stock[i] > 0:
		selected = i
		sling.prepare(reagents[i])
	_refresh()

func _refresh() -> void:
	hud.update_stock(stock, selected, phase == Phase.READY)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		GameManager.restart_game()
		return
	if phase == Phase.READY:
		for i in reagents.size():
			if event.is_action_pressed(reagents[i].shortcut):
				_select(i)
				return
		sling.handle_input(event)

func _on_released() -> void:
	phase = Phase.THROW
	stock[selected] -= 1
	_refresh()

func _on_launched(shot: Projectile) -> void:
	phase = Phase.FLIGHT
	shot.moved.connect(camera.track)
	shot.landed.connect(_on_landed)

func _on_landed(point: Vector2, body: Object) -> void:
	if body:
		var reagent := reagents[selected]
		$Effects.impact(point, reagent)
		reagent.apply(point, body, hall.blocks)
	camera.end_flight()
	phase = Phase.SETTLING

func _physics_process(dt: float) -> void:
	if phase == Phase.READY and hall.targets == 0:
		_finish()
	elif phase == Phase.SETTLING and hall.advance_settling(dt):
		if hall.targets == 0 or stock.max() == 0:
			_finish()
		else:
			phase = Phase.READY
			_select(selected if stock[selected] > 0 else stock.find(stock.max()))

func _finish() -> void:
	phase = Phase.RESULT
	_refresh()
	sling.finish(hall.targets == 0)
	# Physics continues during the result animation.
	if hall.targets > 0:
		hall.cleared.connect(sling.finish.bind(true), CONNECT_ONE_SHOT)
	await get_tree().create_timer(1.25, false).timeout
	GameManager.finish_game(hall.targets == 0)
