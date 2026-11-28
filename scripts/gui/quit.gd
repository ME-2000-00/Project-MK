extends Button


# Called when the node enters the scene tree for the first time.
#	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed() -> void:
	get_tree().quit()
