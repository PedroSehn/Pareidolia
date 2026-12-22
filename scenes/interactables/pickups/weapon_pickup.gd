class_name WeaponPickup
extends StaticBody3D
## Arma no mundo. Ao interagir, entra no WeaponInventory de quem interagiu e some.
## Se a pessoa já tiver essa arma, recebe um carregamento de munição dela.

@export var weapon_scene: PackedScene

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)


func _on_interacted(interactor: Node3D) -> void:
	var inventory: WeaponInventory = WeaponInventory.find_on(interactor)
	if inventory == null:
		return
	inventory.acquire_weapon(weapon_scene)
	queue_free()
