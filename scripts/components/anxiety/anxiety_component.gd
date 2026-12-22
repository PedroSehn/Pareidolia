class_name AnxietyComponent
extends Node
## Estado psicológico de quem o possui (o jogador).
##
## Apenas armazena, aumenta, reduz e comunica o nível de ansiedade. Quem sofre
## as consequências (arma, câmera, áudio, HUD) conecta-se a anxiety_changed;
## este componente não conhece nenhum deles.

## level vai de 0.0 (calmo) a 1.0 (pânico).
signal anxiety_changed(level: float)

## Quanto o nível cai por segundo durante a recuperação.
@export var recovery_rate: float = 0.08
## Segundos sem novos estímulos antes de a ansiedade começar a cair.
@export var recovery_delay: float = 2.0

var level: float = 0.0

var _time_since_increase: float = 0.0


## Fontes de ansiedade chamam este método. Para fontes contínuas, passe amount * delta.
func add_anxiety(amount: float) -> void:
	if amount <= 0.0:
		return
	_time_since_increase = 0.0
	_set_level(level + amount)


func _process(delta: float) -> void:
	_time_since_increase += delta
	if level > 0.0 and _time_since_increase >= recovery_delay:
		_set_level(level - recovery_rate * delta)


func _set_level(value: float) -> void:
	var clamped: float = clampf(value, 0.0, 1.0)
	if is_equal_approx(clamped, level):
		return
	level = clamped
	anxiety_changed.emit(level)
