class_name WatchedFeedback
extends CanvasLayer
## Avisa o jogador de que uma criatura o está observando: bordas vermelhas pulsando e um
## som contínuo "dentro da cabeça". Reage ao sinal WatchedComponent.watched_changed.

## Velocidade (1/s) com que o efeito surge e some. Some mais devagar: a sensação persiste.
const FADE_IN_SPEED: float = 2.0
const FADE_OUT_SPEED: float = 0.8
## Batidas por segundo do som; a pulsação da tela acompanha.
const BEAT_RATE: float = 1.4
const SILENT_DB: float = -60.0

@export var max_volume_db: float = -4.0

@onready var screen_effect: ColorRect = $ScreenEffect
@onready var audio: AudioStreamPlayer = $Audio

var _target_intensity: float = 0.0
var _intensity: float = 0.0
var _material: ShaderMaterial


func _ready() -> void:
	_material = screen_effect.material as ShaderMaterial
	_apply()


## Chamado pelo sinal watched_changed.
func set_watched(is_watched: bool) -> void:
	_target_intensity = 1.0 if is_watched else 0.0


func _process(delta: float) -> void:
	var speed: float = FADE_IN_SPEED if _target_intensity > _intensity else FADE_OUT_SPEED
	_intensity = move_toward(_intensity, _target_intensity, speed * delta)
	_apply()


func _apply() -> void:
	var active: bool = _intensity > 0.0
	screen_effect.visible = active
	if active and not audio.playing:
		audio.play()
	elif not active and audio.playing:
		audio.stop()
	if not active:
		return
	# Curva suave: o efeito cresce devagar no início, como algo invadindo os sentidos.
	var amount: float = smoothstep(0.0, 1.0, _intensity)
	_material.set_shader_parameter("intensity", amount)
	_material.set_shader_parameter("beat_phase", fmod(audio.get_playback_position() * BEAT_RATE, 1.0))
	audio.volume_db = lerpf(SILENT_DB, max_volume_db, sqrt(amount))
