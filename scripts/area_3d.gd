extends Area3D

@export var void_damage := 10

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D :
		body.health -= void_damage
		body.global_position = get_parent_node_3d().get_spawn_points().get(randi_range(0, get_parent_node_3d().get_spawn_points().size() - 1)).position
		body.velocity = Vector3.ZERO
