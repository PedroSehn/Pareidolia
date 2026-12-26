class_name NightResult
extends CanvasLayer
## Tela provisória do fim do turno. Pausa o jogo; interagir recomeça a noite.

@onready var _label: Label = $Background/Label


func _ready() -> void:
	hide()
	set_process_unhandled_input(false)


func show_result(door_was_broken: bool) -> void:
	var outcome: String = "Uma porta foi quebrada durante a noite." if door_was_broken else "Nenhuma porta foi quebrada."
	_label.text = "06:00\nFim do turno.\n\n%s\n\n[E] Recomeçar a noite" % outcome
	show()
	get_tree().paused = true
	set_process_unhandled_input(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		get_tree().paused = false
		get_tree().reload_current_scene.call_deferred()
