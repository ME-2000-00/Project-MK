class_name MapScene
extends Node3D

signal load_in()

@export var spawn_points : Array[Node3D]
@onready var jorb_spawners: Node = $jorb_spawners
@onready var ambinece: AudioStreamPlayer = $ambinece

func _ready() -> void:
	load_in.connect(func() : ambinece.play())

func get_spawn_points() -> Array[Node3D] :
	return spawn_points

func spawn_jorbs() :
	for jorb: Orb_Spawner in jorb_spawners.get_children() :
		jorb.spawn_orb()
