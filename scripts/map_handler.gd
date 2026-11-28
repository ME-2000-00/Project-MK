class_name MapHandler
extends Node

@export var Maps: Array[MapResource]
@export var loaded_map: int




func load_map(index: int) -> void:
	
	var map = Maps.get(index).map.instantiate()
	map.name = "MAP:%s" % str(index)
	loaded_map = index
	
	print(get_tree().current_scene.get_child(0))
	for child in get_tree().current_scene.get_child(0).get_children() :
		print(child)
		get_tree().current_scene.get_child(0).remove_child(child)
	
	get_tree().current_scene.add_child(map)
	
	print("current map: %s" % Maps.get(index).map_name)
