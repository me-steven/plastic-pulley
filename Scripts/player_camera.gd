extends Node3D

@onready var _shoulder: bool = true
@onready var _is_focused: bool = false
@onready var _camera: Camera3D = get_node_or_null("Node3D/Camera3D")
@onready var _spring_arm: SpringArm3D = get_node_or_null("Node3D/SpringArm3D")
@onready var _default_length: float = 6.0
@onready var _focus_length: float = 3.0

const SHOULDER_OFFSET: float = .5

func get_focus_state() -> bool:
	return _is_focused

func focus() -> void:
	_is_focused = true
	return

func unfocus() -> void:
	_is_focused = false
	return

func change_shoulder() -> void:
	_shoulder = !_shoulder
	return

func _camera_position_update() -> void:
	_camera.position.z = _spring_arm.get_hit_length()
	return

func _shift_camera() -> void:
	_camera.position.x = lerpf(_camera.position.x, _spring_arm.position.x, .1)
	_camera.position.z = lerpf(_camera.position.z, _spring_arm.spring_length, .2)
	return

func _process(_delta) -> void:
	if _camera.position.x != _spring_arm.position.x || _camera.position.z != _spring_arm.spring_length:
		_shift_camera()
	
	if _is_focused:
		_spring_arm.spring_length =  _focus_length
	else:
		_spring_arm.spring_length = _default_length
	
	if _shoulder:
		_spring_arm.position.x = SHOULDER_OFFSET
	else:
		_spring_arm.position.x = -SHOULDER_OFFSET
	return
