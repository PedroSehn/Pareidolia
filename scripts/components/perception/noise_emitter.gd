class_name NoiseEmitter
extends Node
## Ruído que a entidade faz (o jogador): avisa as criaturas que estão perto o bastante para ouvir.
##
## Quem escuta entra no grupo LISTENER_GROUP e implementa hear_noise(noise_position: Vector3).
## Este componente não conhece as criaturas, e elas não conhecem a origem do ruído.
## Paredes não abafam o som. Deve ser filho direto do corpo da entidade.

const LISTENER_GROUP: StringName = &"noise_listeners"

## Distância (m) em que um tiro é ouvido.
@export var gunshot_radius: float = 30.0
## Distância (m) em que os passos de corrida são ouvidos. Andar é silencioso.
@export var running_radius: float = 9.0
## Velocidade (m/s) a partir da qual os passos fazem barulho.
@export var running_min_speed: float = 3.5
## Intervalo (s) entre os ruídos dos passos.
@export var running_interval: float = 0.4

@onready var _body: CharacterBody3D = get_parent() as CharacterBody3D

var _step_timer: float = 0.0


func _physics_process(delta: float) -> void:
	_step_timer = maxf(_step_timer - delta, 0.0)
	var speed: float = Vector2(_body.velocity.x, _body.velocity.z).length()
	if _step_timer <= 0.0 and speed >= running_min_speed and _body.is_on_floor():
		_step_timer = running_interval
		emit_noise(running_radius)


## Chamado pelo sinal weapon_fired do WeaponInventory.
func emit_gunshot() -> void:
	emit_noise(gunshot_radius)


func emit_noise(radius: float) -> void:
	var origin: Vector3 = _body.global_position
	for listener: Node in get_tree().get_nodes_in_group(LISTENER_GROUP):
		if (listener as Node3D).global_position.distance_to(origin) <= radius:
			listener.call(&"hear_noise", origin)
