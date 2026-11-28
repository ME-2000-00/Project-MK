extends AudioStreamPlayer3D

var timer = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	if timer >= 12 :
		timer = 0
		play()
