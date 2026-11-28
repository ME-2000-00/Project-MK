extends Decal

@onready var life_time: Timer = $life_time
@onready var hit_particles: CPUParticles3D = $hit_particles

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	life_time.start()
	life_time.timeout.connect(has_finished)
	hit_particles.emitting = true


func has_finished() -> void:
	remove_child(life_time)
	get_tree().current_scene.remove_child(self)
