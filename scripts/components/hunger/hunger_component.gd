class_name HungerComponent
extends Node
## Fome de quem o possui (o jogador), de 0 (saciado) a MAX_LEVEL. Aumenta com o tempo e diminui
## ao comer.
##
## Apenas guarda e comunica o estado. Quem enfraquece com a fome conecta-se a weakness_changed;
## este componente não conhece vida, armas nem interface.

## weakness vai de 0.0 (sem efeito) a 1.0 (efeito máximo) e muda só ao trocar de faixa.
signal weakness_changed(weakness: float)

const MAX_LEVEL: float = 100.0
## Abaixo disto não há fome a matar. A fome sobe o tempo todo e quase nunca é exatamente 0.
const MIN_LEVEL_TO_EAT: float = 1.0
## Fome em que começa cada faixa depois da primeira (sem efeito).
const STAGE_LEVELS: Array[float] = [40.0, 70.0, 100.0]
## Fraqueza de cada faixa, incluindo a primeira.
const STAGE_WEAKNESS: Array[float] = [0.0, 0.3, 0.6, 1.0]

## Minutos reais, fora das pausas, para ir de 0 a MAX_LEVEL sem comer.
@export var minutes_to_max: float = 60.0

var level: float = 0.0
## Faixa atual: 0 (sem efeito) a STAGE_LEVELS.size().
var stage: int = 0


## Procura a fome entre os filhos de um corpo (o do jogador).
static func find_on(body: Node) -> HungerComponent:
	if body == null:
		return null
	for child: Node in body.get_children():
		if child is HungerComponent:
			return child as HungerComponent
	return null


func _process(delta: float) -> void:
	add_hunger(MAX_LEVEL / (minutes_to_max * 60.0) * delta)


func add_hunger(amount: float) -> void:
	_set_level(level + amount)


## Devolve false, sem efeito, se não há fome.
func eat(hunger_reduction: float) -> bool:
	if level < MIN_LEVEL_TO_EAT:
		return false
	_set_level(level - hunger_reduction)
	return true


func _set_level(value: float) -> void:
	level = clampf(value, 0.0, MAX_LEVEL)
	var new_stage: int = 0
	for stage_level: float in STAGE_LEVELS:
		if level >= stage_level:
			new_stage += 1
	if new_stage != stage:
		stage = new_stage
		weakness_changed.emit(STAGE_WEAKNESS[stage])
