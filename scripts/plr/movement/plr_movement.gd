extends CharacterBody3D

@export var BASE_SPEED: float = 7.0
@export var RUN_SPEED: float = 12.0
@export var MAX_SPEED: float = 24.0				# hard horizontal clamp (optional, but recommended)

@export var GROUND_ACCEL: float = 30.0			# snappy ground accel
@export var AIR_ACCEL: float = 8.0				# air accel strength
@export var AIR_WISH_SPEED_CAP: float = 3.0		# air wishspeed cap (scaled to your speeds)

@export var FRICTION: float = 6.0				# ground friction
@export var JUMP_VELOCITY: float = 6.0
@export var AUTO_BHOP: bool = true				# hold jump to keep hopping like Source

@export var CAMERA_SENS: float = 0.002
@export var cam: Camera3D
@export var offset_cam: Vector3 = Vector3(0, 0.6, 0)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
	# If your camera lives under a SubViewport, it won't inherit player rotation automatically.
	# So we manually follow position + yaw.
	cam.global_position = global_position + offset_cam
	var r := cam.global_rotation
	r.y = global_rotation.y
	cam.global_rotation = r

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("QUIT"):
		get_tree().quit()

	if event is InputEventMouseMotion:
		rotation.y -= event.relative.x * CAMERA_SENS			# yaw on player body

		cam.rotation.x -= event.relative.y * CAMERA_SENS		# pitch on camera only
		cam.rotation.x = clampf(cam.rotation.x, -PI * 0.5, PI * 0.5)

func _physics_process(delta: float) -> void:
	# simple respawn
	if global_position.y < -3.0:
		global_position = Vector3(0, 3, 0)
		velocity = Vector3.ZERO

	var input_vec := Input.get_vector("A", "D", "W", "S")		# x=right, y=forward
	var wish_local := Vector3(input_vec.x, 0.0, input_vec.y)

	# Transform wish direction by camera orientation (so mouse-look affects wishdir)
	var wish_world := cam.global_transform.basis * wish_local
	wish_world.y = 0.0

	var wish_len := wish_world.length()
	var wish_dir := wish_world / wish_len if wish_len > 0.0001 else Vector3.ZERO

	var target_speed := RUN_SPEED if Input.is_action_pressed("SHIFT") else BASE_SPEED
	var wish_speed := wish_len * target_speed					# keyboard => 0 or target_speed

	if is_on_floor():
		apply_friction(delta)

		var wants_jump := Input.is_action_pressed("SPACE") if AUTO_BHOP else Input.is_action_just_pressed("SPACE")
		if wants_jump:
			velocity.y = JUMP_VELOCITY

		pm_accelerate(wish_dir, wish_speed, GROUND_ACCEL, delta)
	else:
		pm_air_accelerate(wish_dir, wish_speed, delta)

	# gravity (Godot returns a Vector3 pointing down)
	velocity.y += get_gravity().y * delta

	# optional hard clamp horizontal top speed (prevents infinite speed if you later enable bhop gains)
	clamp_horizontal_speed(MAX_SPEED)

	move_and_slide()

func pm_accelerate(wish_dir: Vector3, wish_speed: float, accel: float, delta: float) -> void:
	if wish_dir == Vector3.ZERO or wish_speed <= 0.0:
		return

	# Horizontal-only accel (Quake/Source style)
	var vel_h := Vector3(velocity.x, 0.0, velocity.z)

	var current_speed := vel_h.dot(wish_dir)
	var add_speed := wish_speed - current_speed
	if add_speed <= 0.0:
		return

	var accel_speed := accel * wish_speed * delta
	if accel_speed > add_speed:
		accel_speed = add_speed

	vel_h += accel_speed * wish_dir
	velocity.x = vel_h.x
	velocity.z = vel_h.z

func pm_air_accelerate(wish_dir: Vector3, wish_speed: float, delta: float) -> void:
	if wish_dir == Vector3.ZERO or wish_speed <= 0.0:
		return

	# Critical: wishspeed is based on INPUT, then capped (not based on current velocity length)
	wish_speed = minf(wish_speed, AIR_WISH_SPEED_CAP)
	pm_accelerate(wish_dir, wish_speed, AIR_ACCEL, delta)

func apply_friction(delta: float) -> void:
	var vel_h := Vector3(velocity.x, 0.0, velocity.z)
	var speed := vel_h.length()
	if speed < 0.1:
		velocity.x = 0.0
		velocity.z = 0.0
		return

	var drop := speed * FRICTION * delta
	var new_speed: float = maxf(speed - drop, 0.0)
	vel_h *= new_speed / speed

	velocity.x = vel_h.x
	velocity.z = vel_h.z

func clamp_horizontal_speed(max_h_speed: float) -> void:
	if max_h_speed <= 0.0:
		return

	var vel_h := Vector3(velocity.x, 0.0, velocity.z)
	var speed := vel_h.length()
	if speed > max_h_speed:
		vel_h *= max_h_speed / speed
		velocity.x = vel_h.x
		velocity.z = vel_h.z
