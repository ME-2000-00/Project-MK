extends Node3D

const PLR = preload("uid://cim5haxg4xmsl")

@export var timeout_time := 5

@export var match_amount := 12
@export var current_match := 0

@export var game_is_done := false

@onready var check_box: CheckBox = $SettingsMenu/MarginContainer/VBoxContainer/PanelContainer/CheckBox
@onready var user_name: Label = $AOD/MarginContainer/PanelContainer/MarginContainer/User_name
@onready var mouse_sens: LineEdit = $SettingsMenu/MarginContainer/VBoxContainer/PanelContainer2/LineEdit
@onready var menu_handler: Menu_Handler = $Menu_Handler
@onready var plr_fov: LineEdit = $SettingsMenu/MarginContainer/VBoxContainer/PanelContainer3/LineEdit
@onready var hp: Label = $playerGui/Panel/Label
@onready var round_timer: Timer = $RoundTimer
@onready var time_lable: Label = $AOD/TimeLable
@onready var card_menu: Menu = $CardMenu


var players: Array[CharacterBody3D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	HighLevelNetworkHandler.host_created.connect(on_host_created)
	HighLevelNetworkHandler.joined_game.connect(on_joined)
	
	
	check_box.button_pressed = SettingOptions.auto_bhop
	mouse_sens.text = str(SettingOptions.mouse_sense)
	
	mouse_sens.text_changed.connect(on_new_sens)
	plr_fov.text_changed.connect(on_fov_changed)
	
	user_name.text = "User: %s" % HighLevelNetworkHandler.get_persona_name()

func _process(delta: float) -> void:
	hp.text = "HP: %s" % SettingOptions.PLAYER_HP
	time_lable.text = "Time: %s " % int(round_timer.time_left) + "   Round: %s" % current_match

func on_new_sens(v: String) -> void:
	SettingOptions.mouse_sense = v.to_float()

func on_fov_changed(v: String) -> void:
	if v.to_int() >= 1 and v.to_int() <= 179 :
		SettingOptions.fov = v.to_int()
	
func on_joined() -> void:
	menu_handler.set_menu(1)



func _input(event: InputEvent) -> void:
	if event.is_action_pressed("DEBUGGING") :
		menu_handler.set_menu(4)

# TODO: please just handle it properly somehow
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("QUIT") :
		if !menu_handler.get_visibility(3) :
			menu_handler.set_menu(2)
	elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED :
		menu_handler.set_menu(1) 


func on_host_created() -> void:
	multiplayer.peer_connected.connect(spawn_player)



func spawn_player(id: int) -> void:
	var player := PLR.instantiate() as CharacterBody3D
	player.name = str(id)
	var map_spawn_points : Array[Node3D]
	
	for child in get_children() :
		if child is MapScene :
			map_spawn_points = child.get_spawn_points()
	
	player.position = map_spawn_points.get(id).position
	player.spawn_position = map_spawn_points.get(id).position
	
	add_child(player, true)
	init_player(player)


func init_player(body: CharacterBody3D) -> void:
	for other in players:
		body.add_collision_exception_with(other)
	players.append(body)




func _on_host_pressed() -> void:
	menu_handler.set_menu(1)
	HighLevelNetworkHandler.host_lobby()


func _on_multiplayer_spawner_spawned(node: Node) -> void:
	if node is CharacterBody3D :
		init_player(node)


func _on_playtest_pressed() -> void:
	menu_handler.set_menu(1)
	spawn_player(multiplayer.get_unique_id())


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_check_box_toggled(toggled_on: bool) -> void:
	SettingOptions.auto_bhop = toggled_on


func _on_settings_pressed() -> void:
	menu_handler.set_menu(3)


func _on_return_to_pause_pressed() -> void:
	menu_handler.set_menu(2)


func _on_button_pressed() -> void:
	menu_handler.set_menu(1)


func _on_lobby_menu_lauched_game(player_amount: int) -> void:
	menu_handler.set_menu(1)
	spawn_player(1)
	time_lable.show()
	round_timer.start(timeout_time)
	for child in get_children() :
		if child is MapScene :
			child.load_in.emit()
	


func _on_host_local_pressed() -> void:
	HighLevelNetworkHandler.host_lobby_local()


func _on_join_local_pressed() -> void:
	HighLevelNetworkHandler.join_lobby_local()


func _on_round_timer_timeout() -> void:
	if current_match <= match_amount :
		current_match += 1
		for child in get_children() :
			if child is MapScene :
				child.spawn_jorbs()
	else :
		game_is_done = true
	
	for child in get_children() :
		if child is CharacterBody3D :
			child.can_move = true
			card_menu.spawn_cards(4)


func _on_continue_game_from_card_menu_pressed() -> void:
	menu_handler.set_menu(1)
	
	for child in get_tree().current_scene.get_children() :
		if child is PLAYER :
			if child.dead and child.name == str(get_multiplayer_authority()):
				child.show_gun_and_gui()
				child.cam.current = true
				child.dead = false
				child.health = child.max_health
	
	time_lable.show()
	round_timer.start(timeout_time)
	for child in get_children() :
		if child is MapScene :
			child.load_in.emit()


func _on_ultpnts_pressed() -> void:
	for child in get_tree().current_scene.get_children() :
		if child is PLAYER :
			if child.name == str(get_multiplayer_authority()) :
				child.ult_points += 1


func _on_ultpnts_2_pressed() -> void:
	for child in get_tree().current_scene.get_children() :
		if child is PLAYER :
			if child.name == str(get_multiplayer_authority()) :
				child.ult_points += 5
