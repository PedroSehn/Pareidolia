class_name CameraEffects
extends Camera3D
## Efeitos aplicados à câmera do jogador: coice da visão, golpes, tremor e zoom.
##
## Usa apenas a rotação local da Camera3D. A direção do olhar (yaw/pitch) continua
## sendo do PlayerController, no corpo e no CameraPivot, então os dois não competem.
## Os efeitos são pedidos por sinais (ex.: WeaponInventory.weapon_fired e weapon_aim_changed).

## Velocidade com que a visão sobe até o coice (alta = coice seco).
const KICK_RISE_SPEED: float = 30.0
## Velocidade com que a visão volta à posição original após o coice.
const KICK_RETURN_SPEED: float = 7.0
# Golpe recebido: a cabeça é jogada no sentido do golpe e demora mais a se recompor que no coice.
const HIT_RISE_SPEED: float = 25.0
const HIT_RETURN_SPEED: float = 4.0
const HIT_PITCH_DEGREES: float = 13.0
const HIT_YAW_DEGREES: float = 9.0
const HIT_ROLL_DEGREES: float = 14.0
const HIT_SHAKE_DEGREES: float = 5.0
const HIT_SHAKE_DECAY_PER_SECOND: float = 1.6
## Dano que causa o impacto de força 1. Os limites mantêm golpes fracos perceptíveis e os fortes toleráveis.
const HIT_REFERENCE_DAMAGE: float = 30.0
const HIT_MIN_STRENGTH: float = 0.4
const HIT_MAX_STRENGTH: float = 1.3
const MAX_SHAKE_DEGREES: float = 1.5
const SHAKE_FREQUENCY: float = 40.0
const SHAKE_DECAY_PER_SECOND: float = 3.5
## Distância entre amostras de ruído, para eixos independentes.
const SHAKE_NOISE_OFFSET: float = 1000.0

# Acerto crítico fatal: a visão avança de repente sobre o alvo e volta.
const CRITICAL_KILL_FOV_PUNCH: float = 9.0
const CRITICAL_KILL_FOV_RETURN_SPEED: float = 6.0
const CRITICAL_KILL_SHAKE: float = 1.0

@export var fov_change_speed: float = 10.0

var _default_fov: float = 0.0
var _target_fov: float = 0.0
## FOV do zoom, sem o avanço do acerto crítico.
var _zoom_fov: float = 0.0
var _fov_punch: float = 0.0
## x = pitch, y = yaw, em graus.
var _kick: Vector2 = Vector2.ZERO
var _kick_target: Vector2 = Vector2.ZERO
## Pitch, yaw e roll do golpe, em graus.
var _hit: Vector3 = Vector3.ZERO
var _hit_target: Vector3 = Vector3.ZERO
var _hit_shake: float = 0.0
var _shake: float = 0.0
var _shake_time: float = 0.0
var _shake_noise: FastNoiseLite = FastNoiseLite.new()


func _ready() -> void:
	_default_fov = fov
	_target_fov = fov
	_zoom_fov = fov
	_shake_noise.frequency = 1.0


## kick: x = graus para cima, y = graus para o lado. shake: intensidade de 0 a 1.
func add_recoil(kick: Vector2, shake: float) -> void:
	_kick_target += kick
	_shake = minf(_shake + shake, 1.0)


## Chamado pelo sinal damaged do HealthComponent do jogador.
## direction: sentido do golpe no mundo. Sem direção, vale como um golpe de frente.
func add_hit(damage: float, direction: Vector3) -> void:
	var strength: float = clampf(damage / HIT_REFERENCE_DAMAGE, HIT_MIN_STRENGTH, HIT_MAX_STRENGTH)
	# Relativo ao pai: o próprio nó já está girado pelos efeitos.
	var push: Vector3 = (get_parent() as Node3D).global_basis.inverse() * direction
	push.y = 0.0
	push = push.normalized() if push.length() > 0.01 else Vector3.BACK
	# De frente, a cabeça vai para trás; de costas, para a frente; de lado, tomba para o outro lado.
	_hit_target = Vector3(
		push.z * HIT_PITCH_DEGREES, -push.x * HIT_YAW_DEGREES, -push.x * HIT_ROLL_DEGREES
	) * strength
	_hit_shake = minf(strength, 1.0)


## Chamado pelo sinal weapon_critical_kill.
func add_critical_kill() -> void:
	_fov_punch = CRITICAL_KILL_FOV_PUNCH
	_shake = CRITICAL_KILL_SHAKE


func set_zoom(enabled: bool, zoom_fov: float) -> void:
	_target_fov = zoom_fov if enabled else _default_fov


func _process(delta: float) -> void:
	_zoom_fov = lerpf(_zoom_fov, _target_fov, 1.0 - exp(-fov_change_speed * delta))
	_fov_punch = lerpf(_fov_punch, 0.0, 1.0 - exp(-CRITICAL_KILL_FOV_RETURN_SPEED * delta))
	fov = _zoom_fov - _fov_punch

	_kick_target = _kick_target.lerp(Vector2.ZERO, 1.0 - exp(-KICK_RETURN_SPEED * delta))
	_kick = _kick.lerp(_kick_target, 1.0 - exp(-KICK_RISE_SPEED * delta))

	_hit_target = _hit_target.lerp(Vector3.ZERO, 1.0 - exp(-HIT_RETURN_SPEED * delta))
	_hit = _hit.lerp(_hit_target, 1.0 - exp(-HIT_RISE_SPEED * delta))
	_hit_shake = maxf(_hit_shake - HIT_SHAKE_DECAY_PER_SECOND * delta, 0.0)

	_shake = maxf(_shake - SHAKE_DECAY_PER_SECOND * delta, 0.0)
	_shake_time += delta * SHAKE_FREQUENCY
	# Intensidade quadrática: tremores fracos somem rápido, fortes se destacam.
	var shake_degrees: float = (
		_shake * _shake * MAX_SHAKE_DEGREES + _hit_shake * _hit_shake * HIT_SHAKE_DEGREES
	)
	var shake := Vector3(
		_shake_noise.get_noise_1d(_shake_time),
		_shake_noise.get_noise_1d(_shake_time + SHAKE_NOISE_OFFSET),
		_shake_noise.get_noise_1d(_shake_time + SHAKE_NOISE_OFFSET * 2.0)
	) * shake_degrees

	rotation_degrees = Vector3(_kick.x, _kick.y, 0.0) + _hit + shake
