extends Control



@onready var panel = $Panel
@onready var quit = $Button
@onready var resume = $Button2
@onready var settings = $Button3
var tween: Tween



func _ready() -> void:
	tween = get_tree().create_tween()
	

func _input(event: InputEvent) -> void:
	pass
	#if event.is_action_pressed("ESCAPE"):
		#get_tree().quit()




func _on_button_mouse_entered() -> void:
	pass # Replace with function body.


func _on_button_mouse_exited() -> void:
	pass # Replace with function body.




func _on_button_2_mouse_entered() -> void:
	tween.tween_property(resume, "scale", 2.5, 0.4)
	tween.tween_callback(resume.queue_free)


func _on_button_2_mouse_exited() -> void:
	tween.tween_property(resume, "scale", 1, 0.4)
	tween.tween_callback(resume.queue_free)




func _on_button_3_mouse_entered() -> void:
	pass # Replace with function body.


func _on_button_3_mouse_exited() -> void:
	pass # Replace with function body.
