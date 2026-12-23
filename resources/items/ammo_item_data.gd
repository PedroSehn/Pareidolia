class_name AmmoItemData
extends ItemData
## Dados de uma munição. É o único tipo de item que empilha no inventário.

## Balas por pilha. Acima disso, a munição ocupa outro espaço da grade.
@export var max_stack: int = 50


## Usar carrega a arma (ver WeaponInventory.load_from).
func is_usable() -> bool:
	return true
