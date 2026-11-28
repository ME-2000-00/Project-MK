extends Control



@onready var panel = $Panel
@onready var quit: Button = $Panel/quit
@onready var resume: Button = $Panel/resume
@onready var settings: Button = $Panel/settings

func _on_button_mouse_entered() -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(quit, "offset_transform_scale", Vector2(1.3, 1.3), .2)


func _on_button_mouse_exited() -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(quit, "offset_transform_scale", Vector2(1, 1), .2)




func _on_button_2_mouse_entered() -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(resume, "offset_transform_scale", Vector2(1.3, 1.3), .2)


func _on_button_2_mouse_exited() -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(resume, "offset_transform_scale", Vector2(1, 1), .2)




func _on_button_3_mouse_entered() -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(settings, "offset_transform_scale", Vector2(1.3, 1.3), .2)


func _on_button_3_mouse_exited() -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(settings, "offset_transform_scale", Vector2(1, 1), .2)
