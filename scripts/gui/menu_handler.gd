@tool
@icon("res://images/menu_handler.png")
class_name Menu_Handler
extends Node


@export var shown_menu: int = 0
@export var menus: Array[Menu]



func set_menu(index: int) :
	shown_menu = index

func get_visibility(index: int) -> bool:
	return menus.get(index).visible

func get_menu(index: int) -> Menu:
	return menus.get(index)

## returns True if the currently shown menu is a LobbyMenu
func is_lobby_menu() -> bool:
	return menus.get(shown_menu) is LobbyMenu


func _process(delta: float) -> void:
	var count = 0
	for menu: Menu in menus :
		if count == shown_menu :
			menu.show()
		else :
			if menu != null :
				menu.hide()
		count += 1
