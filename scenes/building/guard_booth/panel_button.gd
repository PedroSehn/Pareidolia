class_name PanelButton
extends StaticBody3D
## Botão do painel da guarita, com uma lâmpada de estado. Só informa que foi apertado.

signal pressed

const BLINK_INTERVAL_MSEC: int = 300

@export var label_text: String = "BOTÃO"

@onready var _label: Label3D = $Label
@onready var _lamp_material: StandardMaterial3D = ($Lamp as MeshInstance3D).mesh.surface_get_material(0)

var _lamp_color: Color = Color.BLACK
var _is_blinking: bool = false


func _ready() -> void:
	_label.text = label_text
	($Interactable as Interactable).prompt_text = label_text.replace("\n", " ")
	($Interactable as Interactable).interacted.connect(_on_interacted)


func _process(_delta: float) -> void:
	var is_lit: bool = not _is_blinking or (Time.get_ticks_msec() / BLINK_INTERVAL_MSEC) % 2 == 0
	_lamp_material.albedo_color = _lamp_color if is_lit else Color.BLACK


func set_lamp(color: Color, blinking: bool = false) -> void:
	_lamp_color = color
	_is_blinking = blinking


func _on_interacted(_interactor: Node3D) -> void:
	($Audio as AudioStreamPlayer3D).play()
	pressed.emit()
