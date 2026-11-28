extends Card


func modify(body: PLAYER) -> void:
	body.max_ammo += incrememt
	body.ammo = body.max_ammo


func _on_button_pressed() -> void:
	var plr : CharacterBody3D
	for child in get_tree().current_scene.get_children() :
		if child is CharacterBody3D and child.name == str(get_multiplayer_authority()):
			add_modifier.emit(child)

	queue_free()
