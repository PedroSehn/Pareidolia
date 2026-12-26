class_name NightEvents
extends Node
## Conduz os acontecimentos da noite conforme o NightData: voltas do morador, falha da câmera e
## surgimento do Wrapper. Cada entidade controla o próprio comportamento.

@export var shift: NightShift
@export var booth: GuardBooth
@export var resident: Resident
@export var wrapper_scene: PackedScene
@export var wrapper_spawn: Marker3D
@export var target_door: ApartmentDoor
@export var result: NightResult

var wrapper: Wrapper
var _pending_rounds: Array[float] = []
var _camera_failed: bool = false


func _ready() -> void:
	_pending_rounds = shift.night.resident_round_hours.duplicate()
	shift.time_advanced.connect(_on_time_advanced)
	shift.shift_ended.connect(_on_shift_ended)
	# O relógio dos dias fica parado à meia-noite: aqui só serve para escurecer as janelas.
	GameClock.set_process(false)
	GameClock.hour = 0
	GameClock.hour_changed.emit(0)
	shift.start.call_deferred()


func _exit_tree() -> void:
	GameClock.reset()
	GameClock.set_process(true)


func _on_time_advanced(hour: float) -> void:
	var night: NightData = shift.night
	booth.show_time(NightShift.format_hour(hour))
	if not _pending_rounds.is_empty() and hour >= _pending_rounds[0]:
		_pending_rounds.remove_at(0)
		resident.start_round()
	if not _camera_failed and night.failing_camera_index >= 0 and hour >= night.camera_failure_hour:
		_camera_failed = true
		booth.cameras[night.failing_camera_index].fail()
	if wrapper == null and night.wrapper_hour >= 0.0 and hour >= night.wrapper_hour:
		_spawn_wrapper()


func _spawn_wrapper() -> void:
	wrapper = wrapper_scene.instantiate()
	wrapper.target_door = target_door
	wrapper.transform = wrapper_spawn.global_transform
	add_child(wrapper)
	# O corredor é estreito: sem isto, um travaria o outro.
	wrapper.add_collision_exception_with(resident)
	resident.add_collision_exception_with(wrapper)


func _on_shift_ended() -> void:
	result.show_result(target_door.is_broken)
