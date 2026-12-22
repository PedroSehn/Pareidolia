class_name HealthComponent
extends Node
## Vida de uma entidade. Não conhece interface, animações nem regras anatômicas:
## quem decide quanto dano um impacto causa são as hitboxes (Hitbox).

signal health_changed(current: float, maximum: float)
## Só quando a entidade sofre dano. direction: sentido do golpe no mundo, de quem bate para
## quem apanha (Vector3.ZERO = sem direção definida).
signal damaged(amount: float, direction: Vector3)
signal died

@export var max_health: float = 100.0

var current_health: float
var is_dead: bool = false


func _ready() -> void:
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


## Morte instantânea, independente da vida restante (ex.: tiro num ponto vital).
func kill() -> void:
	apply_damage(current_health)
