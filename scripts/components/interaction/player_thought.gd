class_name PlayerThought
extends Node
## Faz o protagonista pensar ou falar algo quando o objeto é utilizado.
##
## Adicione ao lado do Interactable, no mesmo objeto. Não interfere no que o objeto já
## faz ao ser utilizado: serve tanto para algo que só se observa quanto para um item coletável.

## Frases exibidas em sequência na legenda, uma por vez.
@export_multiline var lines: Array[String] = []


func _ready() -> void:
	for sibling: Node in get_parent().get_children():
		if sibling is Interactable:
			(sibling as Interactable).interacted.connect(_on_interacted)
			return
	push_warning("PlayerThought sem Interactable em %s" % get_parent().get_path())


func _on_interacted(interactor: Node3D) -> void:
	var subtitles: Subtitles = Subtitles.find_on(interactor)
	if subtitles:
		subtitles.say(lines, self)
