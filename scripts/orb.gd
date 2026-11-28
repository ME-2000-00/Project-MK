class_name ORB
extends Node3D

signal OHNO_IGOTTOUCHED
@export var usable = true

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and usable:
		body.ult_points += 1
		if body.ult_points <= body.max_ult_points :
			OHNO_IGOTTOUCHED.emit()
