class_name CustomCharacter3D extends CharacterBody3D

const CAMERA_UPPER_BOUND: float = -PI/3
const CAMERA_LOWER_BOUND: float = PI/4
const CAMERA_MOUSE_ROTATION_SPEED: float = 0.001
const ROTATION_SPEED: float = TAU * 10.0

@export var _run_speed: float = 2.0
@export var _sprint_speed: float = 5.5
@export var _walk_speed: float = 1.25

@export var max_health: int = 100
@export var max_stamina: int = 100

@onready var _camera_pivot: Node3D = get_node_or_null("player_camera")
@onready var _character_body: MeshInstance3D = get_node_or_null("CollisionShape3D/MeshInstance3D")
@onready var _reset_look: bool = true

var _desire_target: Vector2 = Vector2.ZERO
var _pos_target: Vector2 = Vector2.ZERO
var _direction: Vector3 = Vector3.ZERO
var _status_timer: Timer = Timer.new()
var _look_direction: Vector3 = Vector3(deg_to_rad(-10), 0, 0)

var health: int = 100
var stamina: int = 100

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_status_timer.timeout.connect(_view_reset)
	_status_timer.autostart = false
	add_child(_status_timer)
	_status_timer.start(0.0)
	_camera_pivot.rotation = _look_direction
	return

func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_reset_look = false
	_camera_pivot.rotation.z = 0
	_camera_pivot.orthonormalize()
	
	if event is InputEventMouseMotion:
		_camera_pivot.rotate_y(-event.relative.x * CAMERA_MOUSE_ROTATION_SPEED)
		_camera_pivot.rotate_x(-event.relative.y * CAMERA_MOUSE_ROTATION_SPEED)
		_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, CAMERA_UPPER_BOUND, CAMERA_LOWER_BOUND)
	
	_camera_pivot.rotation.y = wrap(_camera_pivot.rotation.y, -PI, PI)
	
	_status_timer.start(10.0)
	
	return

func _update_desire_target(input_target: Vector3) -> void:
	_desire_target.x = lerpf(_desire_target.x, input_target.x, .05)
	_desire_target.y = lerpf(_desire_target.y, input_target.z, .05)
	
	if _desire_target.length() < .05:
		_desire_target = Vector2.ZERO
		velocity = Vector3.ZERO
	return

func _update_pos_target() -> void:
	_pos_target.x = lerpf(_desire_target.x, _desire_target.x, .02)
	_pos_target.y = lerpf(_desire_target.y, _desire_target.y, .02)
	return

func _move_input() -> void:
	if InputEventKey:
		if Input.is_action_pressed("move_forward"):
			_direction -= _camera_pivot.transform.basis.z
		if Input.is_action_pressed("move_left"):
			_direction -= _camera_pivot.transform.basis.x
		if Input.is_action_pressed("move_backward"):
			_direction += _camera_pivot.transform.basis.z
		if Input.is_action_pressed("move_right"):
			_direction += _camera_pivot.transform.basis.x
	
		if Input.is_action_just_pressed("view_toggle"):
			_camera_pivot.change_shoulder()
	
		if Input.is_action_just_pressed("aim"):
			_camera_pivot.focus()
		
		if Input.is_action_just_released("aim"):
			_camera_pivot.unfocus()
	
		if _direction.length() > 1.0:
			_direction = _direction.normalized()
	
		if Input.is_key_pressed(KEY_ALT):
			_direction *= _walk_speed
		elif Input.is_key_pressed(KEY_SHIFT):
			_direction *= _sprint_speed
		else:
			_direction *= _run_speed
	
	_update_desire_target(_direction)
	
	return

func _view_reset() -> void:
	#_reset_look = true
	_look_direction.y = _character_body.rotation.y
	return

func _character_look_to_camera() -> void:
	_character_body.rotation.y = lerp_angle(_character_body.rotation.y, _camera_pivot.rotation.y, .2)

func _character_look_to_movement():
	_character_body.rotation.y = lerp_angle(_character_body.rotation.y, atan2(-_desire_target.x, -_desire_target.y),.2)
	return

func _process(_delta) -> void:
	if _reset_look:
		_camera_pivot.rotation.x = lerp_angle(_camera_pivot.rotation.x, _look_direction.x, .01)
		_camera_pivot.rotation.y = lerp_angle(_camera_pivot.rotation.y, _look_direction.y, .05)
		_camera_pivot.rotation.z = lerp_angle(_camera_pivot.rotation.z, _look_direction.z, .3)
	return

func _physics_process(delta: float) -> void:
	_direction = Vector3.ZERO
	_move_input()
	
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	velocity.x = lerpf(velocity.x, _pos_target.x, clamp(1.0 / velocity.length(), 0.4, 1.0))
	velocity.z = lerpf(velocity.z, _pos_target.y, clamp(1.0 / velocity.length(), 0.4, 1.0))
	
	_update_pos_target()
	
	if velocity.length() > 0.0:
		if velocity.length() < .01:
			velocity = Vector3.ZERO
		if velocity.length() > 50.0:
			velocity = velocity.normalized() * 50.0
	
	if _camera_pivot.get_focus_state():
			_character_look_to_camera()
	else:
		if _direction.length() > 0:
			_character_look_to_movement()
	
	move_and_slide()
	
	return
