
class_name Friend
extends Control


@onready var label: Label = $MarginContainer/HBoxContainer/Label
@onready var texture_rect: TextureRect = $MarginContainer/HBoxContainer/TextureRect

func set_friend_name(v: String) -> void:
	label.text = v

func set_friend_avatar(image: ImageTexture) -> void:
	texture_rect.texture = image


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	label.text = "a;KSJDFGA;KJGHALK;GHLK"


func _on_button_pressed() -> void:
	pass # Replace with function body.
