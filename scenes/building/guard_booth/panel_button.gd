class_name PanelButton
extends StaticBody3D
## Botão do painel da guarita, com uma lâmpada de estado. Só informa que foi apertado.

signal pressed

@export var label_text: String = "BOTÃO"

@onready var _label: Label3D = $Label
@onready var _lamp_material: StandardMaterial3D = ($Lamp as MeshInstance3D).mesh.surface_get_material(0)


func _ready() -> void:
	_label.text = label_text
	($Interactable as Interactable).prompt_text = label_text.replace("\n", " ")
	($Interactable as Interactable).interacted.connect(_on_interacted)


func set_lamp(color: Color) -> void:
	_lamp_material.albedo_color = color


func _on_interacted(_interactor: Node3D) -> void:
	($Audio as AudioStreamPlayer3D).play()
	pressed.emit()
