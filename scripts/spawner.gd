class_name Orb_Spawner
extends CSGCombiner3D



@export var spawn_point := Vector3(0,1,0)
const ORB = preload("uid://d4evo51g6phc1")


func spawn_orb() -> void: 
	var jorb: ORB = ORB.instantiate()
	jorb.position = spawn_point
	jorb.name = "delete_me_pwease"
	# wtf is this signal name xDc
	jorb.OHNO_IGOTTOUCHED.connect(on_touched)
	add_child(jorb)

func on_touched() -> void:
	for child in get_children() :
		if child is ORB :
			child.usable = false
			remove_child(child)
