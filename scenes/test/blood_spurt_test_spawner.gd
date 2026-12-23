extends Node3D
## Exclusivo de teste: dispara um BloodSpurt a cada uso do botão, alternando direções,
## para observar o jorro e as manchas sem precisar atirar.

## Direções em relação a este nó: -Z aponta para a parede do fundo.
const DIRECTIONS: Array[Vector3] = [
	Vector3(0.0, 0.1, -1.0),   # contra a parede do fundo
	Vector3(0.6, -0.3, -0.5),  # diagonal para o chão e a parede direita
	Vector3(-0.3, 0.8, -0.4),  # para o alto: as gotas caem de volta
]

@export var spurt_scene: PackedScene

var _index: int = 0


func _on_interactable_interacted(_interactor: Node3D) -> void:
	var spurt: Node3D = spurt_scene.instantiate()
	get_tree().current_scene.add_child(spurt)
	var direction: Vector3 = (global_basis * DIRECTIONS[_index % DIRECTIONS.size()]).normalized()
	spurt.global_transform = Transform3D(Basis.looking_at(direction, Vector3.UP), global_position)
	_index += 1
