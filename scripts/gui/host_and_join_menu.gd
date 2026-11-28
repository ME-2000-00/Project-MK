extends Menu


@onready var node_3d: Node3D = $SubViewportContainer/SubViewport/Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	node_3d.rotate_y(delta)
