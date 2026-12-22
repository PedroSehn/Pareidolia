class_name InventoryScreen
extends CanvasLayer
## Tela de inventário: retrato, monitor de batimentos e lista do que o jogador carrega.
## Pausa o jogo enquanto está aberta. É o único lugar em que a condição do jogador aparece.
##
## Apenas exibe: os itens vêm do WeaponInventory e a vida, do HealthComponent. Como o jogo
## fica parado, basta ler os dois ao abrir. Funciona só pelo teclado e não mexe no cursor.

const AMMO_NAMES: Dictionary[StringName, String] = {
	&"9mm": "Munição 9mm",
	&"38_special": "Munição .38 Special",
	&"12g": "Cartuchos 12g",
}
const EQUIPPED_SUFFIX: String = " (equipada)"
const EMPTY_TEXT: String = "Nada."

@export var weapon_inventory: WeaponInventory
@export var health_component: HealthComponent

@onready var heart_monitor: HeartMonitor = %HeartMonitor
@onready var item_list: VBoxContainer = %ItemList


func _ready() -> void:
	hide()


## _input, e não _unhandled_input: Tab também é a tecla de navegação de foco da interface.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if visible:
			close()
		else:
			open()
	elif visible and event.is_action_pressed("ui_cancel"):
		close()
	else:
		return
	get_viewport().set_input_as_handled()


func open() -> void:
	# Pausado por outro sistema, ou morto: não abre.
	if visible or get_tree().paused or health_component.is_dead:
		return
	heart_monitor.set_health_ratio(health_component.current_health / health_component.max_health)
	_refresh_items()
	get_tree().paused = true
	show()


func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false


func _refresh_items() -> void:
	for row: Node in item_list.get_children():
		item_list.remove_child(row)
		row.queue_free()

	for weapon: Firearm in weapon_inventory.weapons:
		var weapon_name: String = weapon.data.display_name
		if weapon == weapon_inventory.current_weapon:
			weapon_name += EQUIPPED_SUFFIX
		_add_row(weapon_name, "%d / %d" % [weapon.magazine_ammo, weapon.data.magazine_size])

	var ammo: Dictionary[StringName, int] = weapon_inventory.get_carried_ammo()
	for ammo_type: StringName in ammo:
		_add_row(AMMO_NAMES.get(ammo_type, String(ammo_type)), str(ammo[ammo_type]))

	if item_list.get_child_count() == 0:
		_add_row(EMPTY_TEXT, "")


func _add_row(item_name: String, amount: String) -> void:
	var row := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = item_name
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	var amount_label := Label.new()
	amount_label.text = amount
	row.add_child(amount_label)
	item_list.add_child(row)
