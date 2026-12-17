extends AudioStreamPlayer
## Zero-Repetition 16-Bit WAV Pitch Pool Player (Godot 4.x)
@export var variants: Array[AudioStream] = []
@export_range(0.0, 0.20) var pitch_jitter := 0.06
var _last_idx := -1

func play_varied() -> void:
	if variants.is_empty(): return
	var idx := randi() % variants.size()
	if variants.size() > 1 and idx == _last_idx:
		idx = (idx + 1) % variants.size()
	_last_idx = idx
	stream = variants[idx]
	pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	play()
