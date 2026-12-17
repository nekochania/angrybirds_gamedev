@tool
@icon("res://addons/indie_2d_fx_lite/icon.svg")
class_name Indie2DFXLite
extends Node
## FREE CC0 Lite Edition — Drop as a child of Sprite2D or AnimatedSprite2D!
## Includes Pixel Outline + Hit Flash + Squash & Stretch + Pitch-Randomized 16-bit WAV SFX.

const LITE_SHADER := preload("res://addons/indie_2d_fx_lite/indie_2d_lite.gdshader")

@export var outline_enabled := true:
	set(v): outline_enabled = v; _sync()
@export var outline_color := Color(0.08, 0.05, 0.16, 1.0):
	set(v): outline_color = v; _sync()
@export_range(0.0, 4.0, 0.5) var outline_width := 1.0:
	set(v): outline_width = v; _sync()
@export var sfx_variants: Array[AudioStream] = []

var _mat: ShaderMaterial
var _base_scale := Vector2.ONE

func _ready() -> void:
	var p := get_parent()
	if p is CanvasItem:
		_mat = ShaderMaterial.new()
		_mat.shader = LITE_SHADER
		p.material = _mat
		if p is Node2D:
			_base_scale = p.scale
		_sync()

func _sync() -> void:
	if _mat == null: return
	_mat.set_shader_parameter("outline_enabled", outline_enabled)
	_mat.set_shader_parameter("outline_color", outline_color)
	_mat.set_shader_parameter("outline_width", outline_width)

func hit_flash(duration := 0.12, color := Color.WHITE) -> void:
	if _mat == null: return
	_mat.set_shader_parameter("flash_color", color)
	_mat.set_shader_parameter("hit_flash", 1.0)
	var tw := create_tween()
	tw.tween_method(func(v: float): _mat.set_shader_parameter("hit_flash", v), 1.0, 0.0, duration)

func play_squash_stretch(sx := 1.25, sy := 0.78, duration := 0.16) -> void:
	var p := get_parent()
	if not (p is Node2D): return
	p.scale = Vector2(_base_scale.x * sx, _base_scale.y * sy)
	var tw := create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "scale", _base_scale, duration)

func play_random_sfx(jitter := 0.08) -> void:
	if sfx_variants.is_empty(): return
	var ap := AudioStreamPlayer.new()
	ap.stream = sfx_variants[randi() % sfx_variants.size()]
	ap.pitch_scale = randf_range(1.0 - jitter, 1.0 + jitter)
	get_tree().current_scene.add_child(ap)
	ap.play()
	ap.finished.connect(ap.queue_free)
