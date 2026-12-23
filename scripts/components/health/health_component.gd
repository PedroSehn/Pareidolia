class_name HealthComponent
extends Node
## Vida de uma entidade. Não conhece interface, animações nem regras anatômicas:
## quem decide quanto dano um impacto causa são as hitboxes (Hitbox).

signal health_changed(current: float, maximum: float)
## Só quando a entidade sofre dano. direction: sentido do golpe no mundo, de quem bate para
## quem apanha (Vector3.ZERO = sem direção definida).
signal damaged(amount: float, direction: Vector3)
signal died

## Fração da vida máxima normal que resta com a fraqueza no máximo.
const WEAKEST_MAX_HEALTH_RATIO: float = 0.5

@export var max_health: float = 100.0

var current_health: float
## Vida máxima sem fraqueza. max_health é a que vale no momento.
var normal_max_health: float
var is_dead: bool = false


func _ready() -> void:
	normal_max_health = max_health
	current_health = max_health


func apply_damage(amount: float, direction: Vector3 = Vector3.ZERO) -> void:
	if is_dead or amount <= 0.0:
		return
	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, max_health)
	damaged.emit(amount, direction)
	if current_health <= 0.0:
		is_dead = true
		died.emit()


## Recupera vida, até o máximo. Devolve false se não teve efeito (vida cheia ou entidade morta).
func heal(amount: float) -> bool:
	if is_dead or amount <= 0.0 or current_health >= max_health:
		return false
	current_health = minf(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)
	return true


## Reduz a vida máxima conforme a fraqueza (0 a 1). A vida atual acompanha na mesma proporção:
## enfraquecer não fere, e recuperar-se devolve tudo.
func set_weakness(weakness: float) -> void:
	if is_dead:
		return
	var health_ratio: float = current_health / max_health
	max_health = normal_max_health * lerpf(1.0, WEAKEST_MAX_HEALTH_RATIO, weakness)
	current_health = max_health * health_ratio
	health_changed.emit(current_health, max_health)


## Morte instantânea, independente da vida restante (ex.: tiro num ponto vital).
func kill() -> void:
	apply_damage(current_health)
