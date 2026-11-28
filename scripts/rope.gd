extends CSGCombiner3D






@export var bodies: Array[CharacterBody3D]
@export var force := 30

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for body: CharacterBody3D in bodies :
		body.velocity.y = force


func _on_jump_area_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D :
		bodies.append(body)


func _on_jump_area_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D :
		bodies.remove_at(bodies.find(body))
