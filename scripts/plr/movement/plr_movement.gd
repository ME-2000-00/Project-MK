class_name PLAYER
extends CharacterBody3D

@export var JUMP_VELOCITY: float = 6.0

@export var cam: Camera3D
@export var cam_holder: Node3D
var mouse_input = Vector2.ZERO
@export var dead := false

@export var offset_cam: Vector3 = Vector3(0, 1.79, 0)
@export var spawn_position := Vector3.ZERO
@export var can_move := false
#@export var ACCURACCY: float = 1
@export var health = 150
@export var max_health = 150
@export var ammo = 6
@export var max_ammo = 6
@export var damage = 25
@export var mags = -1
@export var DEBUG: bool

@export var cam_tilt: float = 1
@export var wpn_tilt: float = 1
@export var weapon_rot_amount: float = 1

@export var hand_point: Node3D
@export var raycast: RayCast3D
@export var air_control_curve: Curve
@export var ult_points = 0
@export var max_ult_points = 5

# source sause
@export var auto_bhop := false
@export var air_cap := 0.85
@export var temp_air_ctrl := 3.0
@export var air_accel := 800.0
@export var air_move_speed := 500.0

@export var WALK_SPEED: float = 7
@export var RUN_SPEED: float = 8.5
@export var MAX_SPEED: float = 40.0
@export var ground_accel := 14.0
@export var ground_deccel := 10.0
@export var ground_friction := 6.0

@export var CROUCH_TRANSLATE := 0.7
@export var CROUCH_JUMP_ADD := CROUCH_TRANSLATE * 0.9
@export var is_crouched := false
@export var is_vaulting := false
@export var is_walrunning := false
@export var can_shoot := true
@export var current_speed := 0


@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var original_height = collision_shape.shape.height
@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D
@onready var vault_ray_cast: RayCast3D = $Vault_ray_cast
@onready var speed_lable: Label = $CamHolder/Camera3D/color_boost_and_limit/speed_lable

# located in a viewport
@onready var revolver: Node3D = $"CamHolder/Camera3D/svgm/gun_mod3el_viewport/hand point/REVOLVER"
@onready var revolver_model: Node3D = $"CamHolder/Camera3D/svgm/gun_mod3el_viewport/hand point/REVOLVER/revolver_model"

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var ult_loadup_bar: ProgressBar = $CamHolder/Camera3D/color_boost_and_limit/ult_loadup_bar

# audio 3D's
@onready var shoot_audio_stream: AudioStreamPlayer3D = $shoot_audio_stream
@onready var shoot_empty_audio_stream: AudioStreamPlayer3D = $shoot_empty_audio_stream

# timers
@onready var wal_run_timer: Timer = $WalRunTimer
@onready var air_cotrol_timer: Timer = $AirControlTimer

@onready var muzzle_flash: CPUParticles3D = $"CamHolder/Camera3D/svgm/gun_mod3el_viewport/hand point/REVOLVER/revolver_model/muzzle_flash"


const BULLET_HOLE = preload("uid://8ovmsfscrpun")
const REVOLVER_COLORFULL = preload("uid://btgas2biu0nah")
const REVOLVER = preload("uid://bq0r8qmvolndb")
const GRENADE = preload("uid://dlvo5xd8p5cu3")



signal update_health(new_healt: int)

var wall_normal
var direction
var input_vec: Vector2
var wish_dir := Vector3.ZERO

func get_move_speed() -> float:
	if is_crouched :
		return WALK_SPEED * 0.8
	if Input.is_action_pressed("SHIFT") :
		
		return RUN_SPEED
	else : 
		return WALK_SPEED

func get_jump_vel() -> float:
	air_cotrol_timer.start()
	
	return JUMP_VELOCITY

func _ready() -> void:	
	collision_shape.shape = collision_shape.shape.duplicate()
	mesh_instance_3d.mesh = mesh_instance_3d.mesh.duplicate()
	ult_loadup_bar.max_value = max_ult_points
	
	if randi_range(0, 10) == 0 :
		var model: Node3D = REVOLVER_COLORFULL.instantiate()
		revolver_model.add_child(model)
	else :
		var model: Node3D = REVOLVER.instantiate()
		revolver_model.add_child(model)

	if !is_multiplayer_authority() : return
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	cam.current = true
	
	cam_holder.global_position = global_position + offset_cam
	
	# bind animation relative things here
	animation_player.animation_finished.connect(func(name: String) : if name == "shoot" or name == "reload": can_shoot = true)
	

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func clip_vel(normal: Vector3, overbounce: float, delta: float) -> void:
	var backoff = velocity.dot(normal) * overbounce
	
	if backoff >= 0 :
		return
	
	var change: Vector3 = normal * backoff
	velocity -= change
	
	var adjust := velocity.dot(normal)
	if adjust < 0.0 :
		velocity -= normal * adjust

func is_surface_too_steep(normal: Vector3) -> bool:
	var max_slope_ang_dot = Vector3(0,1,0).rotated(Vector3(1.0,0,0), floor_max_angle).dot(Vector3(0,1,0))
	
	if normal.dot(Vector3(0,1,0)) < max_slope_ang_dot :
		return true
	return false


func _on_croutch(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	var was_crouched_last_frame = is_crouched
	if Input.is_action_pressed("CTRL") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		is_crouched = true
	elif is_crouched and not test_move(transform, Vector3(0, CROUCH_TRANSLATE, 0)):
		is_crouched = false

	var translate_y_if_possible := 0.0
	if was_crouched_last_frame != is_crouched and not is_on_floor():
		translate_y_if_possible = CROUCH_JUMP_ADD if is_crouched else -CROUCH_JUMP_ADD
	if translate_y_if_possible != 0.0:
		var result = KinematicCollision3D.new()
		test_move(transform, Vector3(0, translate_y_if_possible, 0), result)
		position.y += result.get_travel().y

func _update_crouch_visual(delta: float) -> void:
	cam_holder.position.y = move_toward(cam_holder.position.y, offset_cam.y * CROUCH_TRANSLATE if is_crouched else offset_cam.y, 7.0 * delta)

	var target_height = original_height - CROUCH_TRANSLATE if is_crouched else original_height
	collision_shape.shape.height = target_height
	collision_shape.position.y = target_height / 2
	mesh_instance_3d.mesh.height = target_height
	mesh_instance_3d.position.y = target_height / 2
	
	

func _handle_ground_physics(delta: float) -> void:
	
	var cur_speed_in_wish_dir = velocity.dot(wish_dir)
	
	var add_speed_till_cap = get_move_speed() - cur_speed_in_wish_dir
	
	if add_speed_till_cap > 0 :
		var accel_speed = ground_accel * delta * get_move_speed()
		accel_speed = min(accel_speed, add_speed_till_cap)
		velocity += accel_speed * wish_dir
	
	var control = max(velocity.length(), ground_deccel)
	
	var drop = control * ground_friction * delta
	
	var new_speed = max(velocity.length() - drop, 0.0)
	
	if velocity.length() > 0 :
		new_speed /= velocity.length()
	
	velocity *= new_speed



func _handle_air_physics(delta: float) -> void:
	velocity -= get_gravity() * delta
	
	var cur_speed_in_wish_dir = velocity.dot(wish_dir)
	# im calling it chopped_speed instead of capped_speed cuz i can        UwU
	var mod = air_control_curve.sample(remap(air_cotrol_timer.time_left, 0.0, air_cotrol_timer.wait_time, 0.0, 1.0))
	var chopped_speed = min((air_move_speed * wish_dir).length(), air_cap + (mod * temp_air_ctrl))
	
	var add_speed_till_cap = chopped_speed - cur_speed_in_wish_dir
	
	if add_speed_till_cap > 0 :
		var accel_speed = air_accel * air_move_speed * delta
		accel_speed = min(accel_speed, add_speed_till_cap)
		# add a way to increase the influense of wish_dir for a bit when in air AFTER A JUMP
		
		if velocity.length() > MAX_SPEED :
			var diff = velocity.length() - MAX_SPEED
			velocity += (accel_speed - diff) * wish_dir
		else : 
			velocity += accel_speed * wish_dir

		
	if is_on_wall() :
		
		if is_surface_too_steep(get_wall_normal()) :
			motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
		else :
			motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
		
		clip_vel(get_wall_normal(), 1, delta)


func vault(ledge: Vector3, normal: Vector3, delta: float) -> bool:
	# headcheck
	var space_state = get_world_3d().direct_space_state
	var querry = PhysicsRayQueryParameters3D.create(
		ledge,
		ledge + Vector3(0.0,2.2,0.0),
		collision_mask
	)
	querry.exclude = [self]
	var result = space_state.intersect_ray(querry)
	if result : return false
	
	is_vaulting = true
	# TODO: replace with a solution that keeps velocity somehow
	var speed = current_speed
	if is_crouched :
		velocity = Vector3.ZERO
	else :
		# retain 80% of original speed
		velocity = normal.cross(basis.x) * (speed * .8)
	
	# basically just the forwards vector of the CharacterBody3D
	var forward = -global_transform.basis.z
	var destination = ledge + forward * 0.1
	
	var start = global_position
	var mid = start.lerp(destination, 0.5) + Vector3(0,0.5,0)
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_method(bez_move.bind(start, mid, destination + Vector3(0.0,0.2,0.0)), 0.0, 1.0, 0.2)
	tween.tween_callback(func(): is_vaulting = false)
	
	return true
	

func bez_move(t: float, start: Vector3, mid: Vector3, end: Vector3) -> void:
	var a = start.lerp(mid, t)
	var b = mid.lerp(end, t)
	global_position = a.lerp(b, t)




func _process(_delta: float) -> void:
	_update_crouch_visual(_delta)
	
	if !is_multiplayer_authority() or dead: return
	cam.fov = SettingOptions.fov
	ult_loadup_bar.value = ult_points
	
	if health <= 0:
		dead = true
	
	# shooting
	if Input.is_action_just_pressed("SHOOT") and can_shoot and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and can_move:
		if ammo > 0 :
			muzzle_flash.emitting = true
			shoot_audio_stream.play()
			
			ammo -= 1
			
			if raycast.is_colliding():
				var other = raycast.get_collider()
				
				if other is PLAYER :
					other.recvDamage.rpc_id(other.get_multiplayer_authority())
				else :
					var bullet_hole: Decal = BULLET_HOLE.instantiate()
					
					bullet_hole.look_at_from_position(raycast.get_collision_point(),raycast.get_collision_point() - raycast.get_collision_normal())
					
					get_tree().current_scene.add_child(bullet_hole, true)
		else :
			shoot_empty_audio_stream.play()
		
		animation_player.play("shoot")
		can_shoot = false
		






	# reloading
	if Input.is_action_just_pressed("RELOAD") and can_move:
		animation_player.play("reload")
		can_shoot = false
		ammo = max_ammo
	
	
	
	if Input.is_action_just_pressed("INSPECT") and can_move:
		pass
	

	# what to do with you?  
	if Input.is_action_just_pressed("E") and can_move and ult_points == max_ult_points:
		for i in range(5):
			var g: Grenade = GRENADE.instantiate()
			var base_dir = cam_holder.global_basis.z
			var spread_dir = randomize_direction(base_dir, 10.0)
			
			g.position = cam_holder.global_position - (base_dir * 2) + (spread_dir * 0.3)


			g.apply_force(spread_dir * 40)

			get_tree().current_scene.add_child(g, true)
		ult_points = 0






func camera_tilt(tilt_dir: Vector2, delta: float) -> void:
	if cam :
		cam.rotation.z = lerp(cam.rotation.z, -tilt_dir.x * cam_tilt, 10 * delta)

func weapon_tilt(tilt_dir: Vector2, delta: float) -> void:
	if hand_point :
		hand_point.rotation.z = lerp(hand_point.rotation.z, -tilt_dir.x * wpn_tilt, 20 * delta)

func weapon_sway(delta: float) -> void:
	mouse_input = lerp(mouse_input, Vector2.ZERO, 10 * delta)
	hand_point.rotation.x = lerp(hand_point.rotation.x, mouse_input.y * (weapon_rot_amount * -1), 10 * delta)
	hand_point.rotation.y = lerp(hand_point.rotation.y, mouse_input.x * (weapon_rot_amount * -1), 10 * delta)



func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton :
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel") :
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		

func _input(event: InputEvent) -> void:
	if !is_multiplayer_authority() or dead: return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.y -= event.relative.x * SettingOptions.mouse_sense			# yaw on player body
		cam_holder.rotation.x -= event.relative.y * SettingOptions.mouse_sense		# pitch on camera only
		cam_holder.rotation.x = clampf(cam_holder.rotation.x, -deg_to_rad(89), deg_to_rad(89))
		mouse_input = event.relative



func _physics_process(delta: float) -> void:
	if !is_multiplayer_authority() or is_vaulting or dead: return
	SettingOptions.PLAYER_HP = health

	# maybe remove .normalized on purpose to make WA WD SA SD walking faster xDc
	var input_vec := Input.get_vector("A", "D", "W", "S").normalized()

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		wish_dir = self.global_transform.basis * Vector3(input_vec.x, 0, input_vec.y)
	else :
		wish_dir = Vector3.ZERO
	
	_on_croutch(delta)


	if (Input.is_action_just_pressed("SPACE") or (SettingOptions.auto_bhop and Input.is_action_pressed("SPACE"))) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if vault_ray_cast.is_colliding() :
			if not vault(vault_ray_cast.get_collision_point(), vault_ray_cast.get_collision_normal(), delta) :
				if is_on_floor() :
					# must also be added to jumps from walls
					velocity.y = get_jump_vel()
				
		elif is_on_floor() :
			velocity.y = get_jump_vel()

	if can_move :
		if is_on_floor():
			_handle_ground_physics(delta)
		#elif is_on_wall() :
			## wallrunning
			#_handle_air_physics(delta)

		else :
			_handle_air_physics(delta)

		move_and_slide()
	
	# 1. Grab horizontal velocity only (X and Z axes)
	var horizontal_vel = Vector3(velocity.x, 0, velocity.z)

	# 2. Get the actual speed scalar
	current_speed = horizontal_vel.length()

	# 3. Print it or throw it onto a Debug Label UI
	speed_lable.text = "%s m/s" % snapped(current_speed, 0.01)

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED :
		camera_tilt(input_vec, delta)
		weapon_tilt(input_vec, delta)
		weapon_sway(delta)
	
	
	print(velocity)


@rpc("any_peer")
func recvDamage() :
	health -= damage
	SettingOptions.PLAYER_HP = health
	update_health.emit(health)

func hide_gun_and_gui() -> void:
	revolver.hide()
	$CamHolder/Camera3D/color_boost_and_limit/speed_lable.hide()
	$CamHolder/Camera3D/color_boost_and_limit/ult_loadup_bar.hide()
	$MeshInstance3D.hide()
	
func show_gun_and_gui() -> void:
	revolver.show()
	$CamHolder/Camera3D/color_boost_and_limit/speed_lable.show()
	$CamHolder/Camera3D/color_boost_and_limit/ult_loadup_bar.show()
	$MeshInstance3D.show()

func randomize_direction(dir: Vector3, max_degrees: float) -> Vector3:
	var max_radians = deg_to_rad(max_degrees)
	# random axis perpendicular-ish to dir, then random angle up to max
	var random_axis = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var random_angle = randf_range(0, max_radians)
	return dir.rotated(random_axis, random_angle)
