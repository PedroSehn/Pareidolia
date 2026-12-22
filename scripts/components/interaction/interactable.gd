class_name Interactable
extends Node
## Contrato comum para objetos que o jogador pode utilizar.
##
## Adicione como filho direto de um CollisionObject3D (StaticBody3D, Area3D...).
## O InteractionRay detecta o corpo e chama interact(); o objeto reage
## conectando-se ao sinal interacted, sem que o jogador conheça sua implementação.

signal interacted(interactor: Node3D)

## Texto exibido no HUD quando o objeto está na mira.
@export var prompt_text: String = "Interagir"
@export var enabled: bool = true


func interact(interactor: Node3D) -> void:
	if enabled:
		interacted.emit(interactor)
