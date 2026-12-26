class_name ApartmentDoor
extends StaticBody3D
## Porta trancada de um apartamento habitado, que uma criatura pode quebrar a cabeçadas.
## Trancada também da guarita, resiste mais, mas não para sempre.

signal battered
signal broken

const FALL_TIME: float = 0.45

## Golpes para quebrar a porta sem a tranca da guarita.
@export var strength: float = 6.0
## Quanto cada golpe vale com a tranca ligada.
@export var remote_lock_hit_factor: float = 0.3

@onready var _panel_parts: Array[Node3D] = [$Mesh, $Handle, $Panels]
@onready var _audio: AudioStreamPlayer3D = $BatterAudio

var is_remote_locked: bool = false
var is_broken: bool = false


func set_remote_lock(locked: bool) -> void:
	is_remote_locked = locked


## Ponto (global) de onde se bate na porta, a esta distância (m) dela.
func get_front_point(distance: float) -> Vector3:
	return global_position + global_basis.z * distance


func batter() -> void:
	if is_broken:
		return
	strength -= remote_lock_hit_factor if is_remote_locked else 1.0
	_audio.pitch_scale = randf_range(0.4, 0.5)
	_audio.play()
	battered.emit()
	if strength <= 0.0:
		_break()


func _break() -> void:
	is_broken = true
	($CollisionShape3D as CollisionShape3D).set_deferred("disabled", true)
	($Interactable as Interactable).enabled = false
	# Lascas claras no corredor, para que a invasão se note pela câmera.
	($Debris as Node3D).show()
	# A folha tomba para dentro, em torno da base; o batente fica.
	var pivot := Node3D.new()
	add_child(pivot)
	for part: Node3D in _panel_parts:
		part.reparent(pivot)
	create_tween().tween_property(pivot, "rotation:x", -PI * 0.48, FALL_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	broken.emit()
