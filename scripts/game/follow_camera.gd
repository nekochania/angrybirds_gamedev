extends Camera2D

signal shifted(offset: Vector2)

@onready var home := position
const MAX_PAN := 40.0
const FOLLOW_START := 460.0
const FOLLOW_END := 1080.0
const RESPONSE := 16.0
const IMPACT_HOLD := 0.09

var _target := 0.0
var _pan := 0.0
var _velocity := 0.0
var _hold := 0.0

func track(point: Vector2) -> void:
	_target = MAX_PAN * smoothstep(FOLLOW_START, FOLLOW_END, point.x)

func end_flight() -> void:
	_hold = IMPACT_HOLD

func _process(dt: float) -> void:
	if _hold > 0.0:
		_hold -= dt
		if _hold <= 0.0:
			_target = 0.0
	if _pan == _target and _velocity == 0.0:
		return

	# Exact critically damped spring. Keep velocity continuous at impact.
	var error := _pan - _target
	var slope := _velocity + RESPONSE * error
	var decay := exp(-RESPONSE * dt)
	_pan = _target + (error + slope * dt) * decay
	_velocity = (_velocity - RESPONSE * slope * dt) * decay
	if absf(_pan - _target) < 0.01 and absf(_velocity) < 0.1:
		_pan = _target
		_velocity = 0.0

	# Only snap the displayed position. The spring keeps subpixel precision.
	var next_x := home.x + roundf(_pan)
	if position.x != next_x:
		position.x = next_x
		force_update_scroll()
		shifted.emit(position - home)
