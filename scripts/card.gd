@tool
class_name Card
extends Control


signal add_modifier(body: CharacterBody3D)

@export var incrememt := 5.0

@onready var type: ColorRect = $Control/type

func _ready() -> void:
	add_modifier.connect(modify)

func modify(body: PLAYER) -> void:
	pass
