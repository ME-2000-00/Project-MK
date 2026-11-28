class_name HealthSystem
extends Node

@export var HEALTH: int = 100

func get_health() -> int :
	return HEALTH

func sub_health(v: int) -> void :
	HEALTH -= v
	
func add_health(v: int) -> void :
	HEALTH += v
	
func set_health(v: int) -> void :
	HEALTH = v
