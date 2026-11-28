extends Node3D

@onready var menu_handler: Menu_Handler = $"../Menu_Handler"
@onready var card_menu: Menu = $"../CardMenu"

func get_cam() -> Camera3D :
	return $Camera3D

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotate_y(delta / 2)


func _physics_process(delta: float) -> void:
	for child in get_tree().current_scene.get_children() :
		if child is PLAYER :
			if child.dead :
				get_cam().current = true
				child.hide_gun_and_gui()
				child.can_move = false
				
				menu_handler.set_menu(6)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
