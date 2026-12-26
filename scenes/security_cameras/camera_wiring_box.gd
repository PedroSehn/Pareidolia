class_name CameraWiringBox
extends StaticBody3D
## Caixa de fios onde se conserta uma câmera: segurar a interação, de frente para ela.
## Soltar, virar-se ou se afastar interrompe na hora. O que já foi feito não se perde.

@export var camera: SecurityCamera
## Tempo (s) total do conserto.
@export var repair_time: float = 7.0
## Distância (m) e alinhamento do olhar (cosseno) para continuar consertando.
@export var max_distance: float = 2.2
@export var min_facing: float = 0.75
@export var spark_interval: float = 0.9

@onready var _interactable: Interactable = $Interactable
@onready var _label: Label3D = $Label
@onready var _audio: AudioStreamPlayer3D = $Audio

var is_repairing: bool = false
## De 0 a 1.
var progress: float = 0.0
var _spark_timer: float = 0.0


func _ready() -> void:
	_interactable.interacted.connect(_on_interacted)
	camera.working_changed.connect(_on_camera_working_changed)
	_on_camera_working_changed(camera.is_working)
	set_process(false)


func _process(delta: float) -> void:
	if not Input.is_action_pressed("interact") or not _is_being_looked_at():
		_stop()
		return
	progress += delta / repair_time
	_label.text = "%d%%" % int(progress * 100.0)
	_spark_timer -= delta
	if _spark_timer <= 0.0:
		_spark_timer = spark_interval
		_audio.play()
	if progress >= 1.0:
		_stop()
		camera.repair()


func _on_interacted(_interactor: Node3D) -> void:
	is_repairing = true
	set_process(true)


func _stop() -> void:
	is_repairing = false
	set_process(false)


func _on_camera_working_changed(is_working: bool) -> void:
	_interactable.enabled = not is_working
	progress = 0.0
	_label.text = "" if is_working else "DEFEITO"


func _is_being_looked_at() -> bool:
	var view: Camera3D = get_viewport().get_camera_3d()
	if view == null:
		return false
	var to_box: Vector3 = global_position - view.global_position
	return to_box.length() <= max_distance and to_box.normalized().dot(-view.global_basis.z) >= min_facing
