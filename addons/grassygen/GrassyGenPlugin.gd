@tool
extends EditorPlugin



var Gui

func _enable_plugin() -> void:
	# Add autoloads here.
	print("enabled GrassyGen")


func _disable_plugin() -> void:
	# Remove autoloads here.
	print("dissabled GrassyGen")


func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	Gui = preload("res://addons/grassygen/GrassyGenGUI.tscn").instantiate()
	add_control_to_bottom_panel(Gui, "GrassyGen")

func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	remove_control_from_bottom_panel(Gui)
	Gui.free()
