extends Menu

@export var cards: Array[PackedScene]
@onready var card_storage: Control = $CardStorage
@onready var rot_point: Control = $rot_point

@export var position_curve: Curve
@export var rotation_curve: Curve
@export var card_spacing: float = 120.0
@export var max_rotation_degrees: float = 20.0
@export var arc_height: float = 80.0

func _ready() -> void:
	pass

func spawn_cards(amount: int) -> void:
	for child in card_storage.get_children() :
		child.queue_free()
	
	for i in range(amount):
		var card = cards[randi_range(0, cards.size() - 1)].instantiate()
		card_storage.add_child(card)
		layout_card(card, i, amount)


# yes i generated this code with claude mb T-T
func layout_card(card: Control, index: int, hand_size: int) -> void:
	var hand_ratio := 0.5
	if hand_size > 1:
		hand_ratio = float(index) / (float(hand_size) - 1.0)

	var centered_ratio := hand_ratio - 0.5

	var pos_x := centered_ratio * card_spacing * float(hand_size - 1)
	var pos_y := -position_curve.sample(hand_ratio) * arc_height

	var rot_sign := -1.0 if centered_ratio < 0 else 1.0
	var rot_deg := rot_sign * rotation_curve.sample(abs(centered_ratio) * 2.0) * max_rotation_degrees

	card.position = rot_point.position + Vector2(pos_x, pos_y)
	card.rotation_degrees = rot_deg

	card.pivot_offset = Vector2(card.size.x / 2.0, card.size.y)
