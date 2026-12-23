class_name FoodItemData
extends ItemData
## Dados de um alimento.

## Fome reduzida ao comer. A fome vai de 0 a 100.
@export var hunger_reduction: float = 25.0


func is_usable() -> bool:
	return true
