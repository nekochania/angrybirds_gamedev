extends Node2D

# The window wall is farthest away. The floor stays fixed in world space.
func parallax(camera_offset: Vector2) -> void:
	$Walls.position = (camera_offset*0.68).round()
	$Lintel.position.x = roundf(camera_offset.x*0.43)
	$Conduit.position.x = roundf(camera_offset.x*0.27)
	$Incubator.position.x = 59.0 + roundf(camera_offset.x*0.16)

	$Machinery.position.x = 1184.0 + roundf(camera_offset.x*0.32)
