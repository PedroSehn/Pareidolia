class_name BoothPower
extends Node
## Energia da guarita, uma só reserva para tudo o que ela controla à distância. Não recarrega
## durante a noite.

signal depleted

@export var max_energy: float = 100.0

var energy: float = 0.0
## Consumo (por segundo) de cada controle ligado.
var _drains: Dictionary[StringName, float] = {}


func _ready() -> void:
	energy = max_energy


func _process(delta: float) -> void:
	if energy <= 0.0 or _drains.is_empty():
		return
	for drain: float in _drains.values():
		energy = maxf(energy - drain * delta, 0.0)
	if energy <= 0.0:
		_drains.clear()
		depleted.emit()


## Devolve false se não há energia para ligar.
func set_consumer(id: StringName, is_on: bool, drain_per_second: float) -> bool:
	if not is_on:
		_drains.erase(id)
		return true
	if energy <= 0.0:
		return false
	_drains[id] = drain_per_second
	return true
