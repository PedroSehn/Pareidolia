class_name HealingItemData
extends ItemData
## Dados de um item de cura.

## Vida recuperada ao usar. O jogador tem 100.
@export var heal_amount: float = 35.0


func is_usable() -> bool:
	return true
