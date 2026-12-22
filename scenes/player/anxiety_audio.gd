class_name AnxietyAudio
extends Node
## Coração do jogador: sempre presente, acelera e fica mais alto conforme a ansiedade.
## Reage ao sinal AnxietyComponent.anxiety_changed.
##
## Cada batida é um som próprio, disparado aqui: assim o ritmo acelera sem depender de
## tocar uma gravação inteira mais rápido, o que a deixaria aguda.

## Velocidade (1/s) com que o som acompanha a ansiedade: o coração não dispara de repente.
const FOLLOW_SPEED: float = 0.5

## Em cada par, o primeiro valor vale para o jogador calmo e o segundo para o pânico.
const CALM_BEATS_PER_MINUTE: float = 60.0
const PANIC_BEATS_PER_MINUTE: float = 150.0
const CALM_BEAT_VOLUME_DB: float = -18.0
const PANIC_BEAT_VOLUME_DB: float = -4.0
## Encurta um pouco cada batida, para as duas pancadas caberem no ritmo acelerado.
const PANIC_BEAT_PITCH: float = 1.2

@onready var heartbeat: AudioStreamPlayer = $Heartbeat

var _target_level: float = 0.0
var _level: float = 0.0
## Progresso até a próxima batida (0 a 1).
var _beat_phase: float = 0.0


## Chamado pelo sinal anxiety_changed.
func set_anxiety(level: float) -> void:
	_target_level = level


func _process(delta: float) -> void:
	_level = move_toward(_level, _target_level, FOLLOW_SPEED * delta)
	_update_heartbeat(delta)


func _update_heartbeat(delta: float) -> void:
	_beat_phase += lerpf(CALM_BEATS_PER_MINUTE, PANIC_BEATS_PER_MINUTE, _level) / 60.0 * delta
	if _beat_phase < 1.0:
		return
	_beat_phase = fmod(_beat_phase, 1.0)
	heartbeat.volume_db = lerpf(CALM_BEAT_VOLUME_DB, PANIC_BEAT_VOLUME_DB, _level)
	heartbeat.pitch_scale = lerpf(1.0, PANIC_BEAT_PITCH, _level)
	heartbeat.play()
