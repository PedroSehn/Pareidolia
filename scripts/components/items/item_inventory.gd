class_name ItemInventory
extends Node
## Itens de cura que o jogador carrega e o uso deles. As armas ficam no WeaponInventory.

signal item_added

@export var health_component: HealthComponent

## Quantidade de cada item, na ordem em que foram obtidos.
var items: Dictionary[HealingItemData, int] = {}


## Procura o ItemInventory entre os filhos de quem interagiu (o corpo do jogador).
static func find_on(body: Node) -> ItemInventory:
	if body == null:
		return null
	for child: Node in body.get_children():
		if child is ItemInventory:
			return child as ItemInventory
	return null


func add_item(item: HealingItemData) -> void:
	items[item] = items.get(item, 0) + 1
	item_added.emit()


## Gasta uma unidade e recupera vida. Devolve false, sem gastar, se a cura não teria efeito.
func use_item(item: HealingItemData) -> bool:
	if not items.has(item) or not health_component.heal(item.heal_amount):
		return false
	items[item] -= 1
	if items[item] <= 0:
		items.erase(item)
	return true
