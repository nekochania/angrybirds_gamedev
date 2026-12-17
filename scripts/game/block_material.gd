class_name BlockMaterial
extends Resource

# Stored in the material resources.
enum Substance { WOOD = 0, METAL = 1, STONE = 2, GLASS = 3, BIOMASS = 4 }

@export var substance: Substance
@export var durability: float
@export var mass: float
@export var debris_color: Color
@export var is_core := false
@export var freeze_radius := 50.0
