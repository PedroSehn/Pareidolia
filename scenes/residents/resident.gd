class_name Resident
extends CharacterBody3D
## Morador provisório: sai do apartamento, passa pelos pontos da volta, espera no último e volta.
## Em casa, fica invisível e fora das câmeras.

enum State { HOME, WALKING, WAITING }

const GRAVITY: float = 9.8
const BODY_LAYER: int = 4
const LEG_SWING: float = 0.45

## Pontos da volta, a partir da porta de casa. A volta é feita na ordem inversa.
@export var route: Array[Marker3D] = []
@export var walk_speed: float = 1.2
@export var turn_speed: float = 6.0
@export var wait_time: float = 9.0

@onready var _agent: NavigationAgent3D = $NavigationAgent3D
@onready var _left_leg: Node3D = $Visuals/LeftLeg
@onready var _right_leg: Node3D = $Visuals/RightLeg

var state: State = State.HOME
var _home: Vector3
var _stops: Array[Vector3] = []
var _stop_index: int = 0
var _wait_left: float = 0.0
var _walk_phase: float = 0.0


func _ready() -> void:
	_home = global_position
	_enter_home()


func start_round() -> void:
	if state != State.HOME:
		return
	_stops.clear()
	for marker: Marker3D in route:
		_stops.append(marker.global_position)
	var way_back: Array[Vector3] = _stops.slice(0, -1)
	way_back.reverse()
	_stops.append_array(way_back)
	_stops.append(_home)
	_stop_index = 0
	show()
	collision_layer = BODY_LAYER
	set_physics_process(true)
	_walk_to_stop()


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if state == State.WAITING:
		_wait_left -= delta
		if _wait_left <= 0.0:
			_walk_to_stop()
	elif _agent.is_navigation_finished():
		_on_stop_reached()
	else:
		direction = _agent.get_next_path_position() - global_position
		direction.y = 0.0
		direction = direction.normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	velocity.y = 0.0 if is_on_floor() else velocity.y - GRAVITY * delta
	move_and_slide()
	_update_visuals(direction, delta)


func _walk_to_stop() -> void:
	state = State.WALKING
	_agent.target_position = _stops[_stop_index]


func _on_stop_reached() -> void:
	_stop_index += 1
	if _stop_index >= _stops.size():
		_enter_home()
	elif _stop_index == route.size():
		state = State.WAITING
		_wait_left = wait_time
	else:
		_walk_to_stop()


func _enter_home() -> void:
	state = State.HOME
	velocity = Vector3.ZERO
	collision_layer = 0
	hide()
	set_physics_process(false)


func _update_visuals(direction: Vector3, delta: float) -> void:
	var swing: float = 0.0
	if direction.length() > 0.1:
		var facing := Basis.looking_at(direction, Vector3.UP)
		global_basis = global_basis.orthonormalized().slerp(facing, 1.0 - exp(-turn_speed * delta))
		_walk_phase += delta * walk_speed * 4.5
		swing = sin(_walk_phase) * LEG_SWING
	_left_leg.rotation.x = swing
	_right_leg.rotation.x = -swing
