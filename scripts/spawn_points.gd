@tool
extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Engine.is_editor_hint() :
		for child: Node3D in get_children() :
			DebugDraw3D.draw_sphere(child.position, 0.5, Color.RED)
