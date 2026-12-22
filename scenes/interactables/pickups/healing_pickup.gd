class_name HealingPickup
extends StaticBody3D
## Item de cura no mundo. Ao interagir, entra no ItemInventory de quem interagiu e some.

@export var item: HealingItemData

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)


func _on_interacted(interactor: Node3D) -> void:
	var inventory: ItemInventory = ItemInventory.find_on(interactor)
	if inventory == null:
		return
	inventory.add_item(item)
	queue_free()
