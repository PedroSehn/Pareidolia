class_name HomeArea
extends Area3D
## Delimita o apartamento do protagonista. Serve para saber se alguém está em casa.

const GROUP: StringName = &"home"


## Sem nenhuma HomeArea na cena, todo lugar conta como fora de casa.
static func has_body(body: PhysicsBody3D) -> bool:
	for area: Node in body.get_tree().get_nodes_in_group(GROUP):
		if (area as HomeArea).overlaps_body(body):
			return true
	return false


func _ready() -> void:
	add_to_group(GROUP)
