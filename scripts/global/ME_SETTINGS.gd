class_name SettingOptions
extends Node


enum Menus{
	SETTINGS,
	MAIN_MENU,
	PAUSE_MENU,
	LOBBY_MENU,
	PLAYER_GUI,
	GAME
}

static var auto_bhop := true
static var mouse_sense := 0.001
static var fov := 75 

static var PLAYER_HP := 150

static var MenuState : Menus = Menus.MAIN_MENU
static var friends : Array[FriendResource]
