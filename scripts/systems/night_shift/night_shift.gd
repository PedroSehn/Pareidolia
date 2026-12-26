class_name NightShift
extends Node
## Relógio do turno, da 0h às 6h. Só informa a hora, o início e o fim: quem depende dele
## conecta-se aos sinais. É separado do GameClock, que conta os dias da versão antiga do jogo.

signal shift_started
## Emitido a cada quadro do turno, com a hora em fração (1.5 = 1h30).
signal time_advanced(hour: float)
signal shift_ended

const LAST_HOUR: float = 6.0

@export var night: NightData

var current_hour: float = 0.0
var is_running: bool = false


func start() -> void:
	current_hour = 0.0
	is_running = true
	shift_started.emit()


func _process(delta: float) -> void:
	if not is_running:
		return
	current_hour = minf(current_hour + delta * LAST_HOUR / night.duration_seconds, LAST_HOUR)
	time_advanced.emit(current_hour)
	if current_hour >= LAST_HOUR:
		is_running = false
		shift_ended.emit()


## Ex.: "01:30".
static func format_hour(hour: float) -> String:
	var minutes: int = int(hour * 60.0)
	return "%02d:%02d" % [minutes / 60, minutes % 60]
