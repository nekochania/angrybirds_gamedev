extends Sprite2D
# Drop-In One-Shot Horizontal Sprite Sheet Player for PixelBurst 2D & ShatterKnit 2D (Godot 4)
# Attach to a Sprite2D, assign any PNG sheet from this pack, set hframes = frame_count, and call play_vfx()!

@export var fps: float = 15.0
@export var loop_fx: bool = false
@export var free_on_finish: bool = true

var _elapsed: float = 0.0
var _playing: bool = true

func play_vfx() -> void:
    _elapsed = 0.0
    frame = 0
    _playing = true
    visible = true

func _process(delta: float) -> void:
    if not _playing or hframes <= 1:
        return
    _elapsed += delta
    var idx := int(_elapsed * fps)
    if loop_fx:
        frame = idx % hframes
    elif idx >= hframes:
        _playing = false
        if free_on_finish:
            queue_free()
        else:
            visible = false
    else:
        frame = idx
