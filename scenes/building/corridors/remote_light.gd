class_name RemoteLight
extends Node
## Luz de um trecho do prédio, ligada e desligada da guarita.

@export var light: Light3D

var is_on: bool = false


func _ready() -> void:
	set_on(false)


func set_on(value: bool) -> void:
	is_on = value
	light.visible = value
