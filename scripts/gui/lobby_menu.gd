@icon("res://images/lobby_menu.png")
class_name LobbyMenu
extends Menu



signal LauchedGame(player_amount: int)

@onready var menu_button: MenuButton = $MarginContainer/PanelContainer2/MenuButton
@onready var map_handler: MapHandler = $MapHandler
@onready var label: Label = $MarginContainer/Label
var on_loaded := false
@onready var friend_list: ItemList = $MarginContainer/Control/FriendList
@onready var players: ItemList = $MarginContainer/Control/Players


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	menu_button.get_popup().index_pressed.connect(set_map)
	HighLevelNetworkHandler.joined_game.connect(on_joined)
	
	for map: MapResource in map_handler.Maps :
		menu_button.get_popup().add_item(map.map_name)
	
	for friend: FriendResource in SettingOptions.friends :
		friend_list.add_item(friend.persona_name, friend.avatar, true)
	
	HighLevelNetworkHandler.host_lobby()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !on_loaded :
		set_map(0)
		on_loaded = true


func on_joined(steam_id: int) -> void:
	for friend: FriendResource in SettingOptions.friends :
		if steam_id == friend.steam_id :
			var index = SettingOptions.friends.find(friend)
			friend_list.remove_item(index)
			players.add_item(friend.persona_name, friend.avatar, false)


func set_map(index: int) -> void: 
	print(index)
	label.text = map_handler.Maps.get(index).map_name
	map_handler.load_map(index)

func _on_start_button_pressed() -> void:
	LauchedGame.emit(SettingOptions.friends.size())


func _on_friend_list_item_clicked(index: int, at_position: Vector2, mouse_button_index: int) -> void:
	var friend: FriendResource = SettingOptions.friends.get(index)
	
	print("friend name: %s" % friend.persona_name)
	print("friend id: %s" % friend.steam_id)
	print("lobby id: %s" % HighLevelNetworkHandler.get_lobby_id())
	
	Steam.inviteUserToLobby(HighLevelNetworkHandler.get_lobby_id(), friend.steam_id)
	#var result := Steam.sendMessageToUser(Steam.getSteamID(), "this is a test for automated steam messages".to_utf8_buffer(), Steam.NETWORKING_SEND_RELIABLE, 0)
	#if result != Steam.RESULT_OK:
		#print("Send failed: ", result)
