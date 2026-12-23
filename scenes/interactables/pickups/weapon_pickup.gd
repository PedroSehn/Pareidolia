class_name WeaponPickup
extends StaticBody3D
## Arma no mundo. Ao interagir, entra no WeaponInventory de quem interagiu e some.
## Se a pessoa já tiver essa arma, recebe a munição que está nela. Sem espaço, continua aqui.

@export var weapon_scene: PackedScene
## Balas no pente. -1 = cheio.
@export var magazine_ammo: int = -1

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)


func _on_interacted(interactor: Node3D) -> void:
	var inventory: WeaponInventory = WeaponInventory.find_on(interactor)
	if inventory == null:
		return
	if inventory.acquire_weapon(weapon_scene, magazine_ammo):
		queue_free()
		return
	var subtitles: Subtitles = Subtitles.find_on(interactor)
	if subtitles:
		subtitles.say(ItemPickup.NO_SPACE_LINES, self)
