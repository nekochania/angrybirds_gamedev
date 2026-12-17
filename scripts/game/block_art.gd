extends Control

@onready var surface: ShaderMaterial = $Damage.material
@onready var cracked: TextureRect = get_node_or_null("Cracked")

func _ready() -> void:
	surface.set_shader_parameter("dimensions", size)

func set_stage(stage: int) -> void:
	if cracked:
		$Texture.hide()
		cracked.show()
	surface.set_shader_parameter("stage", stage)

func set_corrosion(amount: float) -> void:
	surface.set_shader_parameter("corrosion", amount)

func heat() -> void:
	surface.set_shader_parameter("heated", true)

func bloom() -> void:
	pivot_offset = size / 2
	$Colony.play(&"bounce")
	surface.set_shader_parameter("saturated", true)

func set_width_factor(factor: float) -> void:
	scale.x = factor
	surface.set_shader_parameter("dimensions", size * scale)

func frost() -> void:
	if has_node("Colony"):
		$Colony.stop()
		$Colony.frame = 4
	surface.set_shader_parameter("heated", false)
	surface.set_shader_parameter("saturated", false)
	surface.set_shader_parameter("frost", true)
	set_corrosion(0.0)
