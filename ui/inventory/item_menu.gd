class_name ItemMenu
extends PanelContainer
## Janela com as opções do item escolhido no inventário. Só informa a escolha.

signal option_chosen(option: Option)

enum Option { USE, MOVE, DROP }

@onready var buttons: Dictionary[Option, Button] = {
	Option.USE: %Use,
	Option.MOVE: %Move,
	Option.DROP: %Drop,
}


func _ready() -> void:
	hide()
	for option: Option in buttons:
		buttons[option].pressed.connect(option_chosen.emit.bind(option))
		# Um só destaque, seja pelo mouse ou pelo teclado.
		buttons[option].mouse_entered.connect(buttons[option].grab_focus)


## Abre ao lado de item_area, sem sair de bounds (os dois no espaço da tela).
func open(item_area: Rect2, bounds: Rect2, can_use: bool) -> void:
	buttons[Option.USE].visible = can_use
	show()
	reset_size()
	var target := Vector2(item_area.end.x + 4.0, item_area.position.y)
	if target.x + size.x > bounds.end.x:
		target.x = item_area.position.x - size.x - 4.0
	target.y = minf(target.y, bounds.end.y - size.y)
	global_position = target
	_get_shown_buttons()[0].grab_focus()


func move_focus(step: int) -> void:
	var shown: Array[Button] = _get_shown_buttons()
	var index: int = shown.find(get_viewport().gui_get_focus_owner())
	shown[posmod(index + step, shown.size())].grab_focus()


func confirm() -> void:
	for option: Option in buttons:
		if buttons[option].has_focus():
			option_chosen.emit(option)
			return


func _get_shown_buttons() -> Array[Button]:
	var shown: Array[Button] = []
	for button: Button in buttons.values():
		if button.visible:
			shown.append(button)
	return shown
