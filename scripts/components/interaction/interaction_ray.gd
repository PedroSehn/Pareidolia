class_name InteractionRay
extends RayCast3D
## Detecta o Interactable à frente da câmera e o aciona com a ação "interact".

## Emitido quando o alvo muda. target é null quando nada interativo está na mira.
signal target_changed(target: Interactable)

## Corpo de quem interage: é ignorado pelo raio e repassado ao Interactable.
@export var interactor_body: CollisionObject3D

var current_target: Interactable = null


func _ready() -> void:
	if interactor_body:
		add_exception(interactor_body)


func _physics_process(_delta: float) -> void:
	var target: Interactable = null
	if is_colliding():
		target = _find_interactable(get_collider())
	if target != current_target:
		current_target = target
		target_changed.emit(current_target)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_target:
		current_target.interact(interactor_body)
		get_viewport().set_input_as_handled()


func _find_interactable(collider: Object) -> Interactable:
	if not collider is Node:
		return null
	for child: Node in (collider as Node).get_children():
		if child is Interactable and (child as Interactable).enabled:
			return child as Interactable
	return null
