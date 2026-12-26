class_name SecurityCamera
extends Node3D
## Câmera de segurança: percebe quem circula na sua área e controla o próprio estado. Quem mostra
## a imagem é o painel da guarita, a partir de view_point.
##
## O alerta não diz a causa: moradores e criaturas disparam o mesmo. O jogador não dispara.

signal motion_changed(has_motion: bool)
signal working_changed(is_working: bool)

@export var display_name: String = "CÂMERA"
## Ponto para onde ela aponta, em relação a este nó.
@export var look_target: Vector3 = Vector3(0, -2, -3)
## Caixa vigiada: tamanho e centro em relação a este nó, sem acompanhar a inclinação.
@export var motion_size: Vector3 = Vector3(4, 3, 4)
@export var motion_center: Vector3 = Vector3.ZERO

@onready var view_point: Marker3D = $ViewPoint
@onready var _motion_area: Area3D = $MotionArea
@onready var _led: MeshInstance3D = $ViewPoint/Led

var is_working: bool = true
## Sem sinal, é sempre falso.
var has_motion: bool = false

var _bodies_inside: int = 0


func _ready() -> void:
	view_point.look_at(to_global(look_target))
	var box := BoxShape3D.new()
	box.size = motion_size
	($MotionArea/CollisionShape3D as CollisionShape3D).shape = box
	_motion_area.position = motion_center
	_motion_area.body_entered.connect(_on_body_count_changed.bind(1))
	_motion_area.body_exited.connect(_on_body_count_changed.bind(-1))


func fail() -> void:
	_set_working(false)


func repair() -> void:
	_set_working(true)


func _set_working(value: bool) -> void:
	if is_working == value:
		return
	is_working = value
	_led.visible = value
	working_changed.emit(is_working)
	_update_motion()


func _on_body_count_changed(_body: Node3D, change: int) -> void:
	_bodies_inside += change
	_update_motion()


func _update_motion() -> void:
	var motion: bool = is_working and _bodies_inside > 0
	if motion != has_motion:
		has_motion = motion
		motion_changed.emit(has_motion)
