extends StaticBody3D
## Objeto exclusivo da cena de teste: alterna a cor ao ser utilizado.
## Serve para validar o contrato Interactable + InteractionRay.

const COLORS: Array[Color] = [
	Color(0.7, 0.7, 0.7),
	Color(0.8, 0.2, 0.2),
	Color(0.2, 0.7, 0.3),
	Color(0.2, 0.4, 0.9),
]

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var _color_index: int = 0
var _material: StandardMaterial3D = StandardMaterial3D.new()


func _ready() -> void:
	_material.albedo_color = COLORS[_color_index]
	mesh_instance.material_override = _material


func _on_interactable_interacted(_interactor: Node3D) -> void:
	_color_index = (_color_index + 1) % COLORS.size()
	_material.albedo_color = COLORS[_color_index]
