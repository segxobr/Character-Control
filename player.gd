extends CharacterBody3D

var SPEED = 15.22
@export var JUMP_VELOCITY = 19.66
@export var FORWARD_PUSH = 7

const MOUSE_SENSITIVITY = 0.122

@onready var camera: Camera3D = $Camera
@onready var collision_shape: CollisionShape3D = $Collesion

var gravity = 60

@onready var walk_sound = $walk

var is_crouching = false
var crouch_speed_multiplier = 0.5
var normal_height = 1.8
var crouch_height = 1.55

var normal_capsule_height = 1.8
var crouch_capsule_height = 0.9
var capsule_radius = 0.5

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_CTRL and event.is_pressed():
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * MOUSE_SENSITIVITY))
		camera.rotate_x(deg_to_rad(-event.relative.y * MOUSE_SENSITIVITY))
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))

	if event.is_action_pressed("crouch"):
		toggle_crouch()

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("run"):
		SPEED = 20
		$Camera/Label.show()
	else:
		SPEED = 15.22
		$Camera/Label.hide()
		
	if not is_on_floor():
		velocity.y -= gravity * delta
		if walk_sound.playing:
			walk_sound.stop()

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		velocity.y = JUMP_VELOCITY
		var forward_direction = -transform.basis.z.normalized()
		velocity += forward_direction * FORWARD_PUSH
	
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var current_speed = SPEED
	if is_crouching:
		current_speed *= crouch_speed_multiplier

	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		
		if not walk_sound.playing and is_on_floor():
			walk_sound.play()
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
		
		if walk_sound.playing:
			walk_sound.stop()
			
	move_and_slide()

	var target_capsule_height = crouch_capsule_height if is_crouching else normal_capsule_height
	var target_camera_height = crouch_height if is_crouching else normal_height

	collision_shape.shape.height = lerp(collision_shape.shape.height, target_capsule_height, 0.1)
	camera.position.y = lerp(camera.position.y, target_camera_height, 0.1)


func toggle_crouch():
	is_crouching = not is_crouching
