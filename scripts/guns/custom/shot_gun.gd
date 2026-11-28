extends GunBase

@export var Player: CharacterBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)


func _reload() -> void:
	print("reloading shot gun")


func _on_shoot_(delta: float) -> void:
	if raycast_info:
		DebugDraw3D.draw_sphere(raycast_info.position, 0.1, Color.RED, 1)
