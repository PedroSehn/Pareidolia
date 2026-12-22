class_name AnxietyZone
extends Area3D
## Fonte de ansiedade contínua: aumenta a ansiedade dos corpos que estão dentro da área.
##
## Para afetar um corpo, ele precisa ter um AnxietyComponent como filho direto.
## Serve para ambientes perturbadores e, no futuro, para a proximidade de criaturas.

@export var anxiety_per_second: float = 0.15


func _ready() -> void:
	# A zona só precisa detectar corpos (máscara). Sem camada, ela não bloqueia
	# raios de interação nem de disparo.
	collision_layer = 0


func _physics_process(delta: float) -> void:
	for body: Node3D in get_overlapping_bodies():
		var anxiety: AnxietyComponent = _find_anxiety_component(body)
		if anxiety:
			anxiety.add_anxiety(anxiety_per_second * delta)


func _find_anxiety_component(body: Node) -> AnxietyComponent:
	for child: Node in body.get_children():
		if child is AnxietyComponent:
			return child as AnxietyComponent
	return null
