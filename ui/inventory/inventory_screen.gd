class_name InventoryScreen
extends CanvasLayer
## Tela de inventário: grade com o que o jogador carrega e, no canto, retrato e monitor de batimentos.
## Pausa o jogo enquanto está aberta. É o único lugar em que a condição do jogador aparece.
##
## Exibe as armas do WeaponInventory, os itens de cura do ItemInventory e a vida do
## HealthComponent. O seletor passa por tudo, mas só os itens de cura
## podem ser usados; quem aplica o uso é o ItemInventory.
## Como o jogo fica parado, basta reler tudo ao abrir e ao usar um item.
## Funciona só pelo teclado e não mexe no cursor.

const AMMO_NAMES: Dictionary[StringName, String] = {
	&"9mm": "Munição 9mm",
	&"38_special": "Munição .38 Special",
	&"12g": "Cartuchos 12g",
}
const AMMO_MODELS: Dictionary[StringName, PackedScene] = {
	&"9mm": preload("res://assets/models/props/ammo_boxes/pistol_9mm/ammo_box_9mm.fbx"),
	&"38_special": preload("res://assets/models/props/ammo_boxes/revolver_38_special/ammo_box_38_special.fbx"),
	&"12g": preload("res://assets/models/props/ammo_boxes/shotgun_12g/ammo_box_12g_red.fbx"),
}
const AMMO_ANGLE_DEGREES: float = 30.0
const ITEM_SLOT: PackedScene = preload("res://ui/inventory/item_slot.tscn")
## Espaços sempre visíveis, mesmo vazios. Não é um limite: com mais itens, a grade cresce.
const MIN_SLOTS: int = 8
const EQUIPPED_SUFFIX: String = " (equipada)"
const EMPTY_TEXT: String = "Nada."
const NOT_HURT_TEXT: String = "Não estou ferido."

@export var weapon_inventory: WeaponInventory
@export var item_inventory: ItemInventory
@export var health_component: HealthComponent

@export_group("Sons")
@export var open_sound: AudioStream
@export var close_sound: AudioStream
@export var move_sound: AudioStream
@export var use_sound: AudioStream
@export var denied_sound: AudioStream

@onready var heart_monitor: HeartMonitor = %HeartMonitor
@onready var item_grid: GridContainer = %ItemGrid
@onready var item_name: Label = %ItemName
## Descrição do item selecionado, ou o motivo de ele não poder ser usado.
@onready var message: Label = %Message
@onready var hint: Label = %Hint
@onready var audio: AudioStreamPlayer = $Audio

## Espaços ocupados, na ordem da grade.
var _slots: Array[ItemSlot] = []
## Item de cura de cada espaço que pode ser usado.
var _usable_items: Dictionary[ItemSlot, HealingItemData] = {}
var _selected_index: int = 0


func _ready() -> void:
	hide()


## _input, e não _unhandled_input: Tab também é a tecla de navegação de foco da interface.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if visible:
			close()
		else:
			open()
	elif not visible:
		return
	elif event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_move_to(wrapi(_selected_index - 1, 0, _slots.size()))
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_move_to(wrapi(_selected_index + 1, 0, _slots.size()))
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("move_forward"):
		_move_row(-1)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_back"):
		_move_row(1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_use_selected()
	else:
		return
	get_viewport().set_input_as_handled()


func open() -> void:
	# Pausado por outro sistema, ou morto: não abre.
	if visible or get_tree().paused or health_component.is_dead:
		return
	_selected_index = 0
	_refresh()
	get_tree().paused = true
	show()
	_play(open_sound)


func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false
	_play(close_sound)


## Muda de linha na mesma coluna; se a linha for mais curta, para no último item dela.
func _move_row(step: int) -> void:
	var row: int = _selected_index / item_grid.columns + step
	var last_row: int = (_slots.size() - 1) / item_grid.columns
	if row < 0 or row > last_row:
		return
	_move_to(mini(_selected_index + step * item_grid.columns, _slots.size() - 1))


func _move_to(index: int) -> void:
	if _slots.is_empty() or index == _selected_index:
		return
	_select(index)
	_play(move_sound)


func _select(index: int) -> void:
	if _slots.is_empty():
		return
	_slots[_selected_index].set_selected(false)
	_selected_index = index
	var slot: ItemSlot = _slots[index]
	slot.set_selected(true)
	item_name.text = slot.item_name
	message.text = slot.description
	hint.visible = _usable_items.has(slot)


func _use_selected() -> void:
	if _slots.is_empty() or not _usable_items.has(_slots[_selected_index]):
		return
	if item_inventory.use_item(_usable_items[_slots[_selected_index]]):
		_refresh()
		_play(use_sound)
	else:
		message.text = NOT_HURT_TEXT
		_play(denied_sound)


func _play(sound: AudioStream) -> void:
	audio.stream = sound
	audio.play()


func _refresh() -> void:
	heart_monitor.set_health_ratio(health_component.current_health / health_component.max_health)
	_rebuild_grid()
	if _slots.is_empty():
		item_name.text = EMPTY_TEXT
		message.text = ""
		hint.hide()
		return
	# O último item da grade pode ter acabado.
	_selected_index = mini(_selected_index, _slots.size() - 1)
	_select(_selected_index)


func _rebuild_grid() -> void:
	for slot: Node in item_grid.get_children():
		item_grid.remove_child(slot)
		slot.queue_free()
	_slots.clear()
	_usable_items.clear()

	for weapon: Firearm in weapon_inventory.weapons:
		var weapon_name: String = weapon.data.display_name
		if weapon == weapon_inventory.current_weapon:
			weapon_name += EQUIPPED_SUFFIX
		_add_item_slot().show_item(
			weapon.data.icon_model,
			weapon.data.icon_angle_degrees,
			weapon_name,
			"%d / %d" % [weapon.magazine_ammo, weapon.data.magazine_size]
		)

	var ammo: Dictionary[StringName, int] = weapon_inventory.get_carried_ammo()
	for ammo_type: StringName in ammo:
		_add_item_slot().show_item(
			AMMO_MODELS.get(ammo_type),
			AMMO_ANGLE_DEGREES,
			AMMO_NAMES.get(ammo_type, String(ammo_type)),
			str(ammo[ammo_type])
		)

	for item: HealingItemData in item_inventory.items:
		var slot: ItemSlot = _add_item_slot()
		slot.show_item(
			item.icon_model,
			item.icon_angle_degrees,
			item.display_name,
			"x%d" % item_inventory.items[item],
			item.description
		)
		_usable_items[slot] = item

	while item_grid.get_child_count() < MIN_SLOTS:
		item_grid.add_child(ITEM_SLOT.instantiate())


func _add_item_slot() -> ItemSlot:
	var slot: ItemSlot = ITEM_SLOT.instantiate() as ItemSlot
	item_grid.add_child(slot)
	_slots.append(slot)
	return slot
