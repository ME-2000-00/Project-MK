class_name Grenade
extends CharacterBody3D

@onready var lifetime: Timer = $Lifetime
const HOLE = preload("uid://csanu2lombsef")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	lifetime.start(8)
	lifetime.timeout.connect(func(): queue_free())

func apply_force(force: Vector3) -> void:
	velocity -= force


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= get_gravity().y * delta

	if is_on_ceiling() or is_on_floor() or is_on_wall():
		explode()
		return  # skip move_and_slide, we're done

	move_and_slide()

func explode() -> void:
	var g: CSGSphere3D = HOLE.instantiate()
	g.position = position
	var mount = get_tree().get_first_node_in_group("railgun_mount")
	if mount:
		mount.add_child(g, true)
	queue_free()
