extends Node3D

@onready var start_pos: Vector3
var time = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_pos = position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time += delta
	position = start_pos + Vector3(0,sin(time * 1.5) * 0.02,0)
