extends Node3D

@export var scope_cam: Camera3D

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	scope_cam.global_transform = global_transform
