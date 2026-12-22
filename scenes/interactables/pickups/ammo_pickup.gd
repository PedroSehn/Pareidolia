class_name AmmoPickup
extends StaticBody3D
## Caixa de munição no mundo. Ao interagir, soma a munição ao WeaponInventory de quem
## interagiu (na arma do mesmo calibre, ou guardada até ela ser obtida) e some.

## Calibre, igual ao WeaponData.ammo_type da arma que usa esta munição.
@export var ammo_type: StringName = &"9mm"
@export var amount: int = 12

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)


func _on_interacted(interactor: Node3D) -> void:
	var inventory: WeaponInventory = WeaponInventory.find_on(interactor)
	if inventory == null:
		return
	inventory.add_ammo(ammo_type, amount)
	queue_free()
