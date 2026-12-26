class_name StairwellWindow
extends Node3D
## Janela de vidro canelado da escada: clara de dia, escura à noite. Só o vidro brilha; ela não
## tem luz própria, porque o renderer Compatibility limita as luzes por objeto.

## Horas do dia claro. Na hora anterior e na posterior, a luz está a meio caminho.
const FIRST_BRIGHT_HOUR: int = 8
const LAST_BRIGHT_HOUR: int = 17

@export var day_glow: float = 0.9
@export var twilight_glow: float = 0.35
@export var night_glow: float = 0.03

@onready var _glass: StandardMaterial3D = ($Pane as MeshInstance3D).mesh.surface_get_material(0)


func _ready() -> void:
	GameClock.hour_changed.connect(_on_hour_changed)
	_on_hour_changed(GameClock.hour)


func _on_hour_changed(hour: int) -> void:
	var glow: float = night_glow
	if hour >= FIRST_BRIGHT_HOUR and hour <= LAST_BRIGHT_HOUR:
		glow = day_glow
	elif hour == FIRST_BRIGHT_HOUR - 1 or hour == LAST_BRIGHT_HOUR + 1:
		glow = twilight_glow
	_glass.emission_energy_multiplier = glow
