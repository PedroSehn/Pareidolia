extends Node3D
## Exclusivo de teste: dispara um BloodSpurt periodicamente, alternando direções,
## para observar o jorro e as manchas sem precisar atirar.

const INTERVAL: float = 2.5
const DIRECTIONS: Array[Vector3] = [
	Vector3(0.0, 0.1, -1.0),   # contra a parede do fundo
	Vector3(0.6, -0.3, -0.5),  # diagonal para o chão e a parede direita
	Vector3(-0.3, 0.8, -0.4),  # para o alto: as gotas caem de volta
]

@export var spurt_scene: PackedScene

var _timer: float = 0.5
var _index: int = 0


func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = INTERVAL
	var spurt: Node3D = spurt_scene.instantiate()
	get_tree().current_scene.add_child(spurt)
	var direction: Vector3 = DIRECTIONS[_index % DIRECTIONS.size()].normalized()
	spurt.global_transform = Transform3D(Basis.looking_at(direction, Vector3.UP), global_position)
	_index += 1
