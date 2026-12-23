class_name ItemPickup
extends StaticBody3D
## Item no mundo (cura, alimento ou munição). Ao interagir, entra no ItemInventory de quem
## interagiu e some. O que não couber continua aqui.

const NO_SPACE_LINES: Array[String] = ["Não tenho espaço para isso."]

@export var item: ItemData
## Balas, se for munição.
@export var amount: int = 1

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)


func _on_interacted(interactor: Node3D) -> void:
	var inventory: ItemInventory = ItemInventory.find_on(interactor)
	if inventory == null:
		return
	amount = inventory.add_item(item, amount)
	if amount <= 0:
		queue_free()
		return
	var subtitles: Subtitles = Subtitles.find_on(interactor)
	if subtitles:
		subtitles.say(NO_SPACE_LINES, self)
